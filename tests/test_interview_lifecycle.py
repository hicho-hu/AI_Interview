from datetime import timedelta

from sqlalchemy import func, select

from app.core.security import utcnow
from app.db.models import Interview, Task, Turn
from app.modules.interview.lifecycle import LIFETIME_EXPIRED
from app.workers.processor import expire_interviews
from tests.conftest import data, interview, login


def paused(client, headers, age):
    row = interview(client, headers)
    data(client.post(f"/api/v1/interviews/{row['id']}/start", headers=headers))
    data(client.post(f"/api/v1/interviews/{row['id']}/pause", headers=headers))
    with client.app.state.runtime.db.session() as db:
        saved = db.get(Interview, row["id"])
        saved.started_at = utcnow() - age
        saved.paused_at = saved.started_at + timedelta(minutes=1)
    return row


def test_pause_does_not_extend_absolute_lifetime_and_early_resume_preserves_deadline(client):
    headers, _ = login(client)
    row = paused(client, headers, timedelta(hours=23, minutes=59))
    path = f"/api/v1/interviews/{row['id']}"
    before = data(client.get(path, headers=headers))
    assert before["status"] == "PAUSED"
    assert 0 < before["lifecycle_remaining_seconds"] <= 60
    resumed = data(client.post(path + "/resume", headers=headers))
    assert resumed["status"] == "IN_PROGRESS"
    assert resumed["lifecycle_expires_at"] == before["lifecycle_expires_at"]
    assert not resumed["lifecycle_expired"]


def test_scheduler_finishes_paused_interview_after_24_hours_once_even_with_failed_answer(client):
    headers, _ = login(client)
    row = paused(client, headers, timedelta(hours=24, minutes=1))
    rt = client.app.state.runtime
    with rt.db.session() as db:
        saved = db.get(Interview, row["id"])
        turn = db.get(Turn, row["current_question"]["id"])
        turn.status = "FAILED"
        started = saved.started_at
    expire_interviews(rt)
    expire_interviews(rt)
    with rt.db.session() as db:
        saved = db.get(Interview, row["id"])
        assert saved.status == "FINISHING" and saved.failure_code == LIFETIME_EXPIRED
        assert saved.ended_at == started + timedelta(hours=24)
        assert db.scalar(select(func.count()).select_from(Task).where(
            Task.aggregate_id == row["id"], Task.event_type == "GENERATE_REPORT")) == 1
    resumed = data(client.post(f"/api/v1/interviews/{row['id']}/resume", headers=headers))
    assert resumed["status"] in ("FINISHING", "COMPLETED")
    assert resumed["lifecycle_expired"] and resumed["lifecycle_remaining_seconds"] == 0


def test_history_expires_the_owners_interview_without_waiting_for_the_worker(client):
    headers, _ = login(client)
    row = paused(client, headers, timedelta(hours=25))
    listed = data(client.get("/api/v1/interviews", headers=headers))["items"]
    entry = next(item for item in listed if item["id"] == row["id"])
    assert entry["status"] == "FINISHING" and entry["lifecycle_expired"]
    other, _ = login(client, "another-owner")
    assert client.get(f"/api/v1/interviews/{row['id']}", headers=other).status_code == 404
