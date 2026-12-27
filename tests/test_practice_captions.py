from sqlalchemy import select

from app.db.models import AICallLog
from app.providers import qwen_realtime
from tests.conftest import data, login
from tests.test_live_conversation import FakeASRSocket
from tests.test_question_practice import seed, start


def setup(client, monkeypatch):
    headers, uid = login(client)
    data(client.post("/api/v1/users/me/consents", headers=headers,
                     json={"consent_type": "MICROPHONE", "policy_version": "1.0"}))
    company, questions = seed(client, 1)
    session = data(start(client, headers, company, questions[0], "start"))
    settings = client.app.state.runtime.settings
    settings.provider_mode, settings.asr_provider = "compatible", "qwen"
    settings.realtime_asr_url = "wss://test.invalid/realtime"
    monkeypatch.setattr(qwen_realtime, "connect", lambda *_: FakeASRSocket())
    return headers, uid, session


def test_practice_streams_partial_and_final_captions_without_submitting_an_answer(client, monkeypatch):
    headers, uid, session = setup(client, monkeypatch)
    path = f"/api/v1/question-practice/sessions/{session['id']}"
    with client.websocket_connect(path + "/live-transcription") as ws:
        ws.send_json({"token": headers["Authorization"][7:], "turn_id": "1", "protocol": 2})
        assert ws.receive_json() == {"type": "ready", "protocol": 1}
        ws.send_bytes(b"\x01\x00" * 1600)
        assert ws.receive_json()["text"] == "我负责组件开发"
        ws.send_json({"type": "finish"})
        assert ws.receive_json()["type"] == "caption"
        final = ws.receive_json()
        assert final["type"] == "complete" and final["text"] == "我负责组件开发。"
    current = data(client.get(path, headers=headers))
    assert current["status"] == "IN_PROGRESS" and current["rounds"][0]["answer"] is None
    with client.app.state.runtime.db.session() as db:
        log = db.scalar(select(AICallLog).where(AICallLog.user_id == uid, AICallLog.call_type == "asr"))
        assert log.status == "SUCCEEDED" and log.interview_id is None and log.turn_id is None
        assert log.units["practice_session_id"] == session["id"]


def test_practice_captions_reject_wrong_owner_round_and_revoked_consent(client, monkeypatch):
    headers, _, session = setup(client, monkeypatch)
    other, _ = login(client, "other")
    path = f"/api/v1/question-practice/sessions/{session['id']}/live-transcription"
    for auth, turn in [(other, "1"), (headers, "2")]:
        with client.websocket_connect(path) as ws:
            ws.send_json({"token": auth["Authorization"][7:], "turn_id": turn})
            assert ws.receive_json()["type"] == "error"
    data(client.delete("/api/v1/users/me/consents/MICROPHONE", headers=headers))
    with client.websocket_connect(path) as ws:
        ws.send_json({"token": headers["Authorization"][7:], "turn_id": "1"})
        assert ws.receive_json()["type"] == "error"
