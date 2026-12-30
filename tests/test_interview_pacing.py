from datetime import timedelta

import pytest
from sqlalchemy import func, select

from app.core.security import utcnow
from app.db.models import Interview, MediaAsset, Task
from app.modules.interview.pacing import time_budget
from app.providers.ai import MockProvider
from tests.conftest import data, interview, login
from tests.test_interview import ANSWER
from tests.test_media_identity import SpeechFixture


def submit(client, headers, path, key):
    row = data(client.get(path, headers=headers))
    return data(
        client.post(
            path + "/turns/" + row["current_question"]["id"] + "/submit",
            headers={**headers, "Idempotency-Key": key},
            json={"text": ANSWER},
        )
    )


def test_question_bank_extends_until_time_insufficient(client):
    headers, _ = login(client)
    row = interview(client, headers, config={"question_count": 1})
    assert "最近两家公司" in row["current_question"]["question"]
    path = "/api/v1/interviews/" + row["id"]
    data(client.post(path + "/start", headers=headers))
    for i in range(3):
        submit(client, headers, path, str(i))
        current = data(client.get(path, headers=headers))
        assert current["status"] == "IN_PROGRESS"
        assert len(current["plan"]["questions"]) == i + 2
    with client.app.state.runtime.db.session() as db:
        db.get(Interview, row["id"]).started_at = utcnow() - timedelta(seconds=865)
    submit(client, headers, path, "last")
    ended = data(client.get(path, headers=headers))
    assert ended["status"] == "COMPLETED"
    assert ended["current_turn_no"] == 4
    assert "感谢您参加本次模拟面试" in ended["closing_message"]
    assert len(data(client.get(path + "/report", headers=headers))["report"]["reviews"]) == 4


def test_model_finish_cannot_end_early_and_time_checked_after_slow_generation(client, monkeypatch):
    headers, _ = login(client)
    row = interview(client, headers, config={"question_count": 1})
    path = "/api/v1/interviews/" + row["id"]
    data(client.post(path + "/start", headers=headers))
    rt = client.app.state.runtime

    class FinishingModel(MockProvider):
        def invoke(self, operation, payload, schema):
            result = super().invoke(operation, payload, schema)
            if operation == "decision":
                result["data"]["action"] = "FINISH"
            return result

    rt.provider = FinishingModel()
    submit(client, headers, path, "early")
    assert data(client.get(path, headers=headers))["status"] == "IN_PROGRESS"

    deadline_crossed = False

    class SlowQuestion(FinishingModel):
        def invoke(self, operation, payload, schema):
            nonlocal deadline_crossed
            result = super().invoke(operation, payload, schema)
            if operation == "question":
                deadline_crossed = True
            return result

    rt.provider = SlowQuestion()
    monkeypatch.setattr(
        "app.modules.ai_engine.service.time_budget",
        lambda config, elapsed: time_budget(config, 865 if deadline_crossed else elapsed),
    )
    submit(client, headers, path, "slow")
    ended = data(client.get(path, headers=headers))
    assert ended["status"] == "COMPLETED" and ended["current_turn_no"] == 2


def test_formal_closing_audio_is_idempotent_and_not_a_scored_turn(client):
    headers, _ = login(client)
    client.app.state.runtime.provider = SpeechFixture()
    row = interview(client, headers, config={"mode": "VOICE", "question_count": 1})
    path = "/api/v1/interviews/" + row["id"]
    data(client.post(path + "/start", headers=headers))
    data(
        client.post(
            path + "/turns/" + row["current_question"]["id"] + "/submit",
            headers={**headers, "Idempotency-Key": "final"},
            json={"text": ANSWER, "end_session": True},
        )
    )
    ended = data(client.get(path, headers=headers))
    assert ended["closing_audio"]["download_url"]
    assert client.get(ended["closing_audio"]["download_url"]).content == b"ID3-test-mp3"
    playback = ended["closing_audio"]["playback_url"]
    assert client.get(playback, headers=headers).content == b"ID3-test-mp3"
    assert client.get(playback).status_code == 401
    other, _ = login(client, "closing-other")
    assert client.get(playback, headers=other).status_code == 404
    assert client.post(path + "/closing-audio", headers=other).status_code == 404
    assert data(client.post(path + "/closing-audio", headers=headers))["closing_audio"]["id"] == ended["closing_audio"]["id"]
    for key in ("finish", "finish-again"):
        data(
            client.post(
                path + "/finish", headers={**headers, "Idempotency-Key": key}, json={"reason": "USER"}
            )
        )
    with client.app.state.runtime.db.session() as db:
        assert (
            db.scalar(
                select(func.count())
                .select_from(MediaAsset)
                .where(MediaAsset.interview_id == row["id"], MediaAsset.turn_id.is_(None))
            )
            == 1
        )
        assert (
            db.scalar(
                select(func.count())
                .select_from(Task)
                .where(Task.aggregate_id == row["id"], Task.event_type == "GENERATE_REPORT")
            )
            == 1
        )
    assert len(data(client.get(path + "/turns", headers=headers))["items"]) == 1
    assert len(data(client.get(path + "/report", headers=headers))["report"]["reviews"]) == 1


def test_closing_speech_can_be_recovered_after_expiry_without_another_report(client):
    headers, _ = login(client)
    client.app.state.runtime.provider = SpeechFixture()
    row = interview(client, headers, config={"mode": "VIDEO"})
    path = "/api/v1/interviews/" + row["id"]
    assert client.post(path + "/closing-audio", headers=headers).status_code == 409
    data(client.post(path + "/start", headers=headers))
    first = data(client.post(path + "/finish", headers={**headers, "Idempotency-Key": "finish"}, json={"reason": "USER"}))
    with client.app.state.runtime.db.session() as db:
        db.get(MediaAsset, first["closing_audio"]["id"]).expires_at = utcnow() - timedelta(seconds=1)
    assert client.get(first["closing_audio"]["playback_url"], headers=headers).status_code == 410
    recovered = data(client.post(path + "/closing-audio", headers=headers))
    assert recovered["closing_audio"]["id"] != first["closing_audio"]["id"]
    assert client.get(recovered["closing_audio"]["playback_url"], headers=headers).content == b"ID3-test-mp3"
    with client.app.state.runtime.db.session() as db:
        assert db.scalar(select(func.count()).select_from(Task).where(
            Task.aggregate_id == row["id"], Task.event_type == "GENERATE_REPORT"
        )) == 1


@pytest.mark.parametrize("elapsed,short,can_ask", [(0, False, True), (810, True, True), (860, True, False)])
def test_time_budget(elapsed, short, can_ask):
    budget = time_budget({"duration_minutes": 15}, elapsed)
    assert budget["short_question"] is short
    assert budget["can_ask"] is can_ask
