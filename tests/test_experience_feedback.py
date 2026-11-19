from sqlalchemy import func, select

from app.db import experience_feedback_repository as repo
from tests.conftest import data, interview, login
from tests.test_admin import admin_login
from tests.test_interview import ANSWER
from tests.test_question_practice import seed, start

RATINGS = {"question_quality": 4, "followup_experience": 5, "pacing": 3, "interaction": 4, "overall": 5}


def test_practice_feedback_stars_optional_text_owner_and_idempotent_update(client):
    headers, uid = login(client)
    other, _ = login(client, "other")
    company, questions = seed(client, 1)
    session = data(start(client, headers, company, questions[0], "start"))
    body = {"practice_session_id": session["id"], "ratings": RATINGS}
    assert client.post("/api/v1/experience-feedback", headers={**headers, "Idempotency-Key": "early"}, json=body).status_code == 409
    data(client.post(f"/api/v1/question-practice/sessions/{session['id']}/answers", headers={**headers, "Idempotency-Key": "answer"}, json={"round_no": 1, "text": ANSWER}))
    data(client.post(f"/api/v1/question-practice/sessions/{session['id']}/finish", headers={**headers, "Idempotency-Key": "finish"}))
    for invalid in (0, 6, 1.5):
        assert client.post("/api/v1/experience-feedback", headers={**headers, "Idempotency-Key": "invalid"}, json={**body,"ratings":{**RATINGS,"overall":invalid}}).status_code == 422
    assert client.post("/api/v1/experience-feedback", headers={**other, "Idempotency-Key": "other"}, json=body).status_code == 404
    first = data(client.post("/api/v1/experience-feedback", headers={**headers, "Idempotency-Key": "rate"}, json=body))["feedback"]
    assert first["practice_session_id"] == session["id"] and first["interview_id"] is None
    assert first["ratings"] == RATINGS and first["comment"] == ""
    exported = data(client.get("/api/v1/experience-feedback", headers=headers))
    assert exported["total"] == 1 and exported["items"][0]["user_id"] == uid
    assert data(client.get("/api/v1/experience-feedback", headers=other))["total"] == 0
    edited = data(client.post("/api/v1/experience-feedback", headers={**headers, "Idempotency-Key": "edit"}, json={**body,"comment":"希望追问更聚焦，交互节奏可以更平稳。"}))["feedback"]
    assert edited["id"] == first["id"] and edited["comment"]
    rt = client.app.state.runtime
    with rt.db.session() as db:
        assert db.scalar(select(func.count()).select_from(repo.table()).where(repo.table().c.user_id == uid)) == 1
        row = repo.find(db, uid, "practice_session_id", session["id"])
        assert edited["comment"] not in row["comment_encrypted"]
    admin, _ = admin_login(client)
    listed = data(client.get("/api/v1/admin/experience-feedback", headers=admin))
    assert listed["items"][0]["practice_session_id"] == session["id"] and listed["items"][0]["comment"] == edited["comment"]


def test_simulated_interview_feedback_binds_interview_flow_and_is_erased_with_account(client):
    headers, uid = login(client)
    row = interview(client, headers)
    path = "/api/v1/interviews/" + row["id"]
    data(client.post(path + "/start", headers=headers))
    data(client.post(path + "/turns/" + row["current_question"]["id"] + "/submit", headers={**headers,"Idempotency-Key":"answer"}, json={"text":ANSWER,"end_session":True}))
    feedback = data(client.post("/api/v1/experience-feedback", headers={**headers,"Idempotency-Key":"rate"}, json={"interview_id":row["id"],"ratings":RATINGS,"comment":"问题贴近岗位，期待更自然的追问。"}))["feedback"]
    assert feedback["interview_id"] == row["id"] and feedback["practice_session_id"] is None
    assert data(client.get(f"/api/v1/experience-feedback?interview_id={row['id']}", headers=headers))["feedback"]["id"] == feedback["id"]
    data(client.delete("/api/v1/users/me/data", headers=headers))
    with client.app.state.runtime.db.session() as db:
        assert repo.find(db, uid, "interview_id", row["id"]) is None
