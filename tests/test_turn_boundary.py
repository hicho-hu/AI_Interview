import pytest
from sqlalchemy import func, select

from app.core.errors import BusinessError
from app.db.models import Task, Turn
from app.modules.interview.turn_boundary import speech_state
from app.providers.ai import MockProvider
from tests.conftest import data, interview, login
from tests.test_live_conversation import setup


class BoundaryProvider(MockProvider):
    def __init__(self):
        self.calls = []
        self.complete = True
        self.confidence = 0.99
        self.invalid_ending = False
        self.failure = False

    def invoke(self, operation, payload, schema):
        if operation != "turn_boundary":
            return super().invoke(operation, payload, schema)
        self.calls.append(payload)
        if self.failure:
            raise BusinessError("AI_PROVIDER_BUSY", "synthetic timeout", 503)
        return {"data": {"complete": self.complete, "confidence": self.confidence,
                         "ending": "从未说过的话" if self.invalid_ending else payload["transcript"][-40:]}}


def boundary(client):
    headers, uid, row, _ = setup(client)
    provider = BoundaryProvider()
    client.app.state.runtime.provider = provider
    path = f"/api/v1/interviews/{row['id']}/turns/{row['current_question']['id']}/answer-boundary"
    return headers, uid, row, provider, path


def check(client, path, headers, text, revision=1, silence=1600):
    return client.post(path, headers=headers,
                       json={"transcript": text, "revision": revision, "silence_ms": silence})


@pytest.mark.parametrize("text", ["", "嗯，嗯。", "呃，那个……", "让我想一下。", "这个问题，我再想想。",
                                  "我还没说完。", "我选择这个方案，因为。", "具体来说，首先。",
                                  "Let me think.", "We selected this approach because."])
def test_thinking_fillers_and_unfinished_clauses_never_finish_even_after_a_long_pause(client, text):
    headers, _, _, provider, path = boundary(client)
    result = data(check(client, path, headers, text, silence=45000))
    assert result["complete"] is False and result["available"] is True
    assert provider.calls == []


@pytest.mark.parametrize("text", ["我回答完了。", "我的回答到这里，谢谢。", "我讲完了", "That's all."])
def test_explicit_end_is_recognized_without_a_model_round_trip(client, text):
    headers, _, _, provider, path = boundary(client)
    result = data(check(client, path, headers, text))
    assert result["complete"] is True and result["wait_ms"] == 400
    assert provider.calls == []


def test_a_completed_narrative_is_cached_and_does_not_advance_or_submit_the_turn(client):
    headers, _, row, provider, path = boundary(client)
    answer = "我先分析接口日志，定位了慢查询，再添加联合索引，最终响应时间从两秒降至两百毫秒。"
    with client.app.state.runtime.db.session() as db:
        count = db.scalar(select(func.count()).select_from(Task))
    result = data(check(client, path, headers, answer))
    assert result["complete"] is True and result["wait_ms"] == 1200
    again = data(check(client, path, headers, answer, revision=12, silence=6000))
    assert again["complete"] is True and again["revision"] == 12
    assert len(provider.calls) == 1 and provider.calls[0]["question"]
    with client.app.state.runtime.db.session() as db:
        turn = db.get(Turn, row["current_question"]["id"])
        assert turn.status == "WAITING_ANSWER" and turn.transcript_encrypted is None
        assert db.scalar(select(func.count()).select_from(Task)) == count


def test_a_grammatical_sentence_is_not_necessarily_an_ended_answer(client):
    headers, _, _, provider, path = boundary(client)
    provider.complete = False
    result = data(check(client, path, headers, "我最近在一家软件公司负责测试工作。"))
    assert result["complete"] is False
    assert len(provider.calls) == 1


def test_negative_verdict_expires_so_a_longer_pause_can_be_reconsidered(client, monkeypatch):
    import time

    headers, _, _, provider, path = boundary(client)
    moment = [time.time()]
    monkeypatch.setattr("app.core.cache.time.time", lambda: moment[0])
    provider.complete = False
    answer = "我通过索引优化降低了接口的响应耗时。"
    assert not data(check(client, path, headers, answer, silence=1400))["complete"]
    provider.complete = True
    moment[0] += 3
    assert data(check(client, path, headers, answer, silence=8000))["complete"]
    assert len(provider.calls) == 2 and provider.calls[-1]["silence_ms"] == 8000


def test_poor_but_complete_answers_are_allowed_to_end_without_forcing_a_story(client):
    headers, _, _, _, path = boundary(client)
    assert data(check(client, path, headers, "这个我不熟悉，不知道怎么回答。"))["complete"] is True


def test_silence_alone_does_not_trigger_a_model_request(client):
    headers, _, _, provider, path = boundary(client)
    assert data(check(client, path, headers, "我修复了这个问题。", silence=200))["complete"] is False
    assert not provider.calls


@pytest.mark.parametrize("failure", ["timeout", "invented_ending", "invalid_boolean", "low_confidence"])
def test_unavailable_or_unreliable_judgments_keep_recording_instead_of_ending(client, failure):
    headers, _, _, provider, path = boundary(client)
    provider.failure = failure == "timeout"
    provider.invalid_ending = failure == "invented_ending"
    if failure == "invalid_boolean":
        provider.complete = "true"
    if failure == "low_confidence":
        provider.confidence = 0.7
    result = data(check(client, path, headers, "我使用联合索引解决了查询问题。"))
    assert result["complete"] is False
    assert result["available"] is (failure == "low_confidence")
    assert len(provider.calls) == 1


def test_turn_boundary_checks_require_owner_current_turn_and_valid_request(client):
    headers, _, row, provider, path = boundary(client)
    other, _ = login(client, "other-boundary-user")
    assert check(client, path, other, "我回答完了。").status_code == 404
    assert check(client, path.replace(row["current_question"]["id"], "stale-turn"), headers,
                 "我回答完了。").status_code == 409
    assert client.post(path, json={"transcript": "我回答完了。", "revision": 1, "silence_ms": 1600}).status_code == 401
    assert check(client, path, headers, "字" * 6001).status_code == 422
    assert check(client, path, headers, "正常回答", silence=-1).status_code == 422
    assert check(client, path, headers, "正常回答", revision=-1).status_code == 422
    data(client.post(f"/api/v1/interviews/{row['id']}/pause", headers=headers))
    assert check(client, path, headers, "我回答完了。").status_code == 409
    assert provider.calls == []


@pytest.mark.parametrize("text", ["我还没说完", "我没有说完", "我刚才提到了‘我回答完了’这句话。"])
def test_quoted_or_negated_finish_words_do_not_count_as_explicit_end(text):
    assert speech_state(text) != "FINISHED"


def test_recovery_transcribes_a_scoped_snapshot_without_submitting_and_caches_asr(client):
    from tests.test_live_conversation import upload_audio
    headers, uid, row, provider, path = boundary(client)
    base = provider.invoke
    calls = []

    def invoke(operation, payload, schema):
        if operation == "asr":
            calls.append(operation)
            return {"data": {"text": "我通过联合索引将接口响应时间降低至两百毫秒。", "confidence": 0.98,
                             "language": "zh-CN", "duration_ms": 1000}}
        return base(operation, payload, schema)

    provider.invoke = invoke
    asset = upload_audio(client, uid, row, b"\x01\x00" * 16000)
    body = {"transcript": "", "asset_id": asset, "revision": 7, "silence_ms": 3000}
    for _ in range(2):
        result = data(client.post(path, headers=headers, json=body))
        assert result["complete"] is True and "联合索引" in result["transcript"]
        assert result["revision"] == 7
    assert calls == ["asr"]
    with client.app.state.runtime.db.session() as db:
        turn = db.get(Turn, row["current_question"]["id"])
        assert turn.status == "WAITING_ANSWER" and turn.transcript_encrypted is None


def test_recovery_rejects_another_interview_or_owner_asset(client):
    from tests.test_live_conversation import upload_audio
    headers, uid, row, _, path = boundary(client)
    asset = upload_audio(client, uid, row, b"\x01\x00" * 16000)
    other, _ = login(client, "recovery-other-owner")
    assert client.post(path, headers=other, json={"transcript":"", "asset_id":asset, "revision":1, "silence_ms":3000}).status_code == 404
    other_row = interview(client, headers, key="recovery-second")
    data(client.post(f"/api/v1/interviews/{other_row['id']}/start", headers=headers))
    other_path = f"/api/v1/interviews/{other_row['id']}/turns/{other_row['current_question']['id']}/answer-boundary"
    assert client.post(other_path, headers=headers, json={"transcript":"", "asset_id":asset, "revision":1, "silence_ms":3000}).status_code == 409
