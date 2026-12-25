import base64
import io
import json
import queue
import wave
from datetime import timedelta

import httpx
from websocket import WebSocketTimeoutException

from app.core.config import Settings
from app.core.errors import BusinessError
from app.core.security import utcnow
from app.db.models import Base, Turn
from app.modules.interview.metrics import summary
from app.modules.interview.policy import InterviewPolicyEngine
from app.modules.interview.predictor import FollowupPredictor
from app.providers.ai import MockProvider
from app.providers.live import live_sink
from tests.conftest import data, login
from tests.test_admin import admin_login
from tests.test_live_conversation import FakeASRSocket, events, setup


def test_flash_live_decision_streams_validated_short_json_with_a_bounded_timeout(monkeypatch):
    from app.providers.compatible import CompatibleProvider
    from app.schemas.contracts import Decision
    from tests.test_qwen_providers import completion_stream, mock_stream

    def handler(request):
        body = json.loads(request.content)
        assert body["stream"] is True and body["enable_thinking"] is False
        assert body["max_tokens"] == 240
        assert request.extensions["timeout"]["read"] == 4
        return httpx.Response(200, headers={"content-type": "text/event-stream"},
                              content=completion_stream(json.dumps({"action": "FOLLOW_UP", "question": "如何验证优化效果？"})))

    mock_stream(monkeypatch, handler)
    provider = CompatibleProvider(Settings(_env_file=None, provider_mode="compatible", provider_model="qwen3.8-flash",
                                          provider_url="https://synthetic.invalid/v1", provider_api_key="synthetic"), None)
    token = live_sink.set(lambda _: None)
    try:
        value = provider.invoke("decision", {"answer": "我增加了联合索引。"}, Decision.model_json_schema())
    finally:
        live_sink.reset(token)
    assert Decision.model_validate(value["data"]).question == "如何验证优化效果？"


def test_fun_asr_uses_binary_pcm_and_normalizes_interim_final_and_heartbeat(monkeypatch):
    from app.providers import fun_realtime, qwen_realtime

    sent, queued = [], queue.Queue()

    class Socket:
        def send(self, raw):
            event = json.loads(raw)
            sent.append(event)
            if event["header"]["action"] == "run-task":
                task_id = event["header"]["task_id"]
                queued.put({"header": {"task_id": task_id, "event": "task-started"}})
                for text, final, heartbeat in (("", False, True), ("我选择", False, False), ("我选择联合索引。", True, False)):
                    queued.put({"header": {"task_id": task_id, "event": "result-generated"},
                                "payload": {"output": {"sentence": {"sentence_id": 1, "text": text,
                                            "sentence_end": final, "heartbeat": heartbeat}}}})
        def send_binary(self, value):
            sent.append(value)
        def recv(self):
            return json.dumps(queued.get_nowait())
        def close(self):
            pass

    monkeypatch.setattr(fun_realtime, "create_connection", lambda *a, **k: Socket())
    settings = Settings(_env_file=None, realtime_asr_provider="fun", realtime_asr_model="fun-asr-realtime",
                        provider_mode="compatible", provider_api_key="synthetic", provider_url="https://dashscope.aliyuncs.com/compatible-mode/v1")
    socket = qwen_realtime.connect(settings, "zh-CN")
    assert json.loads(socket.recv())["type"] == "session.updated"
    assert sent[0]["payload"]["parameters"]["heartbeat"] is True
    assert sent[0]["payload"]["parameters"]["language_hints"] == ["zh"]
    socket.send(json.dumps({"type": "input_audio_buffer.append", "audio": base64.b64encode(b"\x01\x00" * 100).decode()}))
    assert sent[-1] == b"\x01\x00" * 100
    assert json.loads(socket.recv())["text"] == "我选择"
    assert json.loads(socket.recv())["transcript"] == "我选择联合索引。"
    socket.send(json.dumps({"type": "session.finish"}))
    assert sent[-1]["header"]["action"] == "finish-task"


def test_realtime_tts_streams_audio_and_retains_a_playable_archive(monkeypatch):
    from app.providers import qwen_realtime_tts

    pcm = b"\x01\x00" * 1200
    incoming = iter([{"type": "session.created"}, {"type": "session.updated"},
                     {"type": "response.audio.delta", "delta": base64.b64encode(pcm).decode()},
                     {"type": "response.audio.done"}])
    sent, output = [], []

    class Socket:
        def send(self, raw):
            sent.append(json.loads(raw))
        def recv(self):
            return json.dumps(next(incoming))
        def close(self):
            pass

    monkeypatch.setattr(qwen_realtime_tts, "create_connection", lambda *a, **k: Socket())
    settings = Settings(_env_file=None, tts_provider="qwen_realtime", tts_model="qwen3-tts-flash-realtime",
                        tts_voice="Cherry", provider_mode="compatible", provider_api_key="synthetic",
                        dashscope_websocket_url="wss://dashscope.aliyuncs.com/api-ws/v1/inference")
    token = live_sink.set(output.append)
    try:
        result = qwen_realtime_tts.QwenRealtimeTTS(settings).synthesize("请说明你的验证方法。")
    finally:
        live_sink.reset(token)
    assert [event["type"] for event in output] == ["audio_reset", "audio"]
    assert output[-1]["sample_rate"] == 24000
    with wave.open(io.BytesIO(base64.b64decode(result["data"]["audio_base64"])), "rb") as audio:
        assert audio.getframerate() == 24000 and audio.readframes(audio.getnframes()) == pcm
    assert [event["type"] for event in sent] == ["session.update", "input_text_buffer.append", "input_text_buffer.commit", "session.finish"]


def test_slow_or_missing_live_decision_uses_a_bounded_non_scoring_fallback(client):
    headers, _, row, _ = setup(client)

    class FailingDecision(MockProvider):
        def invoke(self, operation, payload, schema):
            if operation == "decision":
                raise BusinessError("AI_PROVIDER_BUSY", "synthetic timeout", 503)
            return super().invoke(operation, payload, schema)

    client.app.state.runtime.provider = FailingDecision()
    output = events(client.post(f"/api/v1/interviews/{row['id']}/turns/{row['current_question']['id']}/submit-stream",
                               headers={**headers, "Idempotency-Key": "fallback"}, json={"text": "我通过慢查询日志定位问题并增加了索引。"}))
    assert any(event["type"] == "notice" for event in output)
    assert output[-1]["task_status"] == "SUCCEEDED"
    assert output[-1]["interview"]["current_question"]["status"] == "WAITING_ANSWER"


def test_supplement_preserves_original_evidence_and_uses_combined_context(client):
    headers, _, row, _ = setup(client)
    original = "我先分析了慢查询日志。"
    first = events(client.post(f"/api/v1/interviews/{row['id']}/turns/{row['current_question']['id']}/submit-stream",
                              headers={**headers, "Idempotency-Key": "original"}, json={"text": original}))[-1]["interview"]
    previous_id, next_id = row["current_question"]["id"], first["current_question"]["id"]
    captured = []

    class Capture(MockProvider):
        def invoke(self, operation, payload, schema):
            if operation == "decision":
                captured.append(payload["answer"])
            return super().invoke(operation, payload, schema)

    client.app.state.runtime.provider = Capture()
    addition = "我补充一下，最后增加了联合索引，响应时间下降到两百毫秒。"
    request_headers = {**headers, "Idempotency-Key": "supplement"}
    payload = {"text": addition, "supplement_to_turn_id": previous_id}
    path = f"/api/v1/interviews/{row['id']}/turns/{next_id}/submit-stream"
    assert events(client.post(path, headers=request_headers, json=payload))[-1]["task_status"] == "SUCCEEDED"
    assert events(client.post(path, headers=request_headers, json=payload))[-1]["task_status"] == "SUCCEEDED"
    assert captured == [original + "\n" + addition]
    rt = client.app.state.runtime
    with rt.db.session() as db:
        old, new = db.get(Turn, previous_id), db.get(Turn, next_id)
        assert rt.security.decrypt(old.transcript_encrypted) == original
        assert rt.security.decrypt(new.transcript_encrypted) == addition
        assert new.turn_type == "SUPPLEMENT" and new.parent_turn_id == old.id
        assert new.question_encrypted == old.question_encrypted


def test_supplement_cannot_rebind_to_another_users_or_nonadjacent_turn(client):
    headers, _, row, _ = setup(client)
    response = client.post(f"/api/v1/interviews/{row['id']}/turns/{row['current_question']['id']}/submit",
                           headers={**headers, "Idempotency-Key": "bad-supplement"},
                           json={"text": "补充", "supplement_to_turn_id": "not-my-turn"})
    assert response.status_code == 409


def test_policy_caps_topic_repetition_and_repeated_inability_without_inferred_attributes():
    config = {"allow_follow_up": True, "max_follow_ups": 3, "max_clarifications": 2}
    decision = {"action": "FOLLOW_UP", "question": "请解释技术原理。", "reason": "", "answer_summary": ""}
    assert InterviewPolicyEngine(config, 2, 0, []).enforce(decision)["action"] == "NEXT_QUESTION"
    history = [{"question": "请解释技术原理？", "answer": "我不熟悉。"}, {"question": "另一个问题", "answer": "这个我不知道。"}]
    assert InterviewPolicyEngine(config, 0, 0, history).enforce(decision)["action"] == "NEXT_QUESTION"


def test_preview_is_invalidated_by_any_correction_or_additional_answer(client):
    headers, uid, row, _ = setup(client)
    text = "我使用Redis缓存热点查询，同时使用消息队列异步更新数据，最终通过幂等处理保证重复消息不会造成错误。"
    rt = client.app.state.runtime
    with rt.db.session() as db:
        predictor = FollowupPredictor(rt, db, uid)
        assert predictor.prepare(row["id"], row["current_question"]["id"], text, 3)
        assert predictor.snapshot(row["current_question"]["id"], text)
        assert predictor.snapshot(row["current_question"]["id"], text + "我还补充了校验。") is None


def test_client_quality_samples_are_owned_idempotent_and_do_not_fabricate_accuracy(client):
    headers, _, row, _ = setup(client)
    path = f"/api/v1/interviews/{row['id']}/realtime-metrics"
    sample = {"sample_id": "switch-one", "client": "WECHAT", "event": "TURN_SWITCH", "duration_ms": 1800,
              "turn_id": row["current_question"]["id"], "outcome": "OK"}
    assert data(client.post(path, headers=headers, json={"samples": [sample]}))["accepted"] == 1
    assert data(client.post(path, headers=headers, json={"samples": [sample]}))["accepted"] == 0
    other, _ = login(client, "other-metric-owner")
    assert client.post(path, headers=other, json={"samples": [sample]}).status_code == 404
    assert client.post(path, headers=headers, json={"samples": [{**sample, "sample_id": "wrong", "turn_id": "foreign"}]}).status_code == 404
    root, _ = admin_login(client)
    quality = data(client.get("/api/v1/admin/realtime-quality", headers=root))
    assert quality["switch_p50_ms"] == 1800 and quality["switch_p95_ms"] == 1800
    assert quality["boundary_accuracy_percent"] is None and quality["labelled_boundaries"] == 0
    assert "text" not in Base.metadata.tables["interview_realtime_metrics"].c
    with client.app.state.runtime.db.session() as db:
        report = summary(db, utcnow() - timedelta(days=1), utcnow() + timedelta(days=1))
        assert report["client_reported"] is True


def test_live_asr_read_timeout_during_thinking_does_not_end_the_answer(client, monkeypatch):
    from app.providers import qwen_realtime

    headers, _, row, _ = setup(client)

    class ThinkingSocket(FakeASRSocket):
        def __init__(self):
            super().__init__()
            self.timed_out = False
        def recv(self):
            if self.items.empty() and not self.timed_out:
                self.timed_out = True
                raise WebSocketTimeoutException("synthetic thinking pause")
            return super().recv()

    settings = client.app.state.runtime.settings
    settings.provider_mode, settings.asr_provider = "compatible", "qwen"
    settings.realtime_asr_url = "wss://test.invalid/realtime"
    monkeypatch.setattr(qwen_realtime, "connect", lambda *_: ThinkingSocket())
    with client.websocket_connect(f"/api/v1/interviews/{row['id']}/live-transcription") as socket:
        socket.send_json({"token": headers["Authorization"][7:], "turn_id": row["current_question"]["id"]})
        assert socket.receive_json()["type"] == "ready"
        socket.send_bytes(b"\x01\x00" * 1600)
        assert socket.receive_json()["type"] == "caption"
        socket.send_json({"type": "finish"})
        assert socket.receive_json()["type"] == "caption"
        assert socket.receive_json()["type"] == "complete"
