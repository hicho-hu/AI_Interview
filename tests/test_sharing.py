import os
from pathlib import Path

import pytest
from alembic.config import Config
from sqlalchemy import inspect, select

from alembic import command
from app.db import share_repository as repo
from app.db.models import Turn
from tests.conftest import data, interview, login


def create(client, headers, body, key="share-1"):
    return data(client.post("/api/v1/shares", headers={**headers, "Idempotency-Key": key}, json=body))


@pytest.mark.skipif(not os.environ.get("TEST_DATABASE_URL"), reason="requires isolated MySQL test database")
def test_mysql_sharing_upgrade_downgrade_and_comments(client):
    rt = client.app.state.runtime
    cfg = Config(str(Path(__file__).parents[1] / "alembic.ini"))
    cfg.attributes["database_url"] = rt.settings.database_url
    names = ("share_links", "share_visits", "share_conversions", "share_challenges", "share_replies")
    inspector = inspect(rt.db.engine)
    for name in names:
        assert inspector.get_table_comment(name)["text"]
        assert all(column.get("comment") for column in inspector.get_columns(name))
    command.downgrade(cfg, "r7bc630ea21")
    assert not set(names) & set(inspect(rt.db.engine).get_table_names())
    command.upgrade(cfg, "head")
    command.check(cfg)


def test_public_share_is_minimal_idempotent_and_revocable_by_owner_only(client):
    owner, uid = login(client)
    shared = create(client, owner, {"scene": "INVITE"})
    assert shared == create(client, owner, {"scene": "INVITE"})
    assert shared["path"].startswith("/pages/share/index?s=")
    public = data(client.get("/api/v1/shares/" + shared["token"]))
    assert not {"user_id", "source_id", "nickname", "score", "snapshot_encrypted"} & set(public)
    another, _ = login(client, "share-not-owner")
    assert client.post("/api/v1/shares/" + shared["token"] + "/revoke", headers=another).status_code == 404
    assert data(client.post("/api/v1/shares/" + shared["token"] + "/revoke", headers=owner))["revoked"]
    assert client.get("/api/v1/shares/" + shared["token"]).status_code == 404


def test_deduped_visits_registration_and_first_interview_are_verified_and_attributed_once(client):
    owner, _ = login(client)
    shared = create(client, owner, {"scene": "INVITE"})
    path = "/api/v1/shares/" + shared["token"]
    payload = {"visitor_id": "synthetic-visitor-00000000000001"}
    visit = data(client.post(path + "/visits", json=payload))
    assert visit == data(client.post(path + "/visits", json=payload))
    guest, uid = login(client, "new-referred-guest")
    claim = {**payload, **visit}
    assert data(client.post(path + "/claim", headers=guest, json=claim))["attributed"]
    data(client.post(path + "/claim", headers=guest, json=claim))
    row = interview(client, guest)
    data(client.post(f"/api/v1/interviews/{row['id']}/start", headers=guest))
    data(client.post(f"/api/v1/interviews/{row['id']}/start", headers=guest))
    with client.app.state.runtime.db.session() as db:
        t = repo.table("share_conversions")
        events = db.execute(select(t.c.event).where(t.c.user_id == uid)).scalars().all()
        assert sorted(events) == ["FIRST_INTERVIEW", "REGISTER"]
        stats = repo.stats(db)[0]
        assert (stats["visitors"], stats["registrations"], stats["first_interviews"]) == (1, 1, 1)
    hijacker, _ = login(client, "claim-not-owner")
    assert client.post(path + "/claim", headers=hijacker, json=claim).status_code == 409


def challenge_link(client, headers, uid):
    row = interview(client, headers)
    rt = client.app.state.runtime
    with rt.db.session() as db:
        turn = db.get(Turn, row["current_question"]["id"])
        turn.competency = "Redis"
        turn.question_encrypted = rt.security.encrypt(
            "张三，你在阿里巴巴A项目如何同步客户13900000000的数据？"
        )
    return create(
        client,
        headers,
        {"scene": "CHALLENGE", "interview_id": row["id"], "turn_id": row["current_question"]["id"]},
    )


def test_personalized_question_becomes_generic_and_challenger_answers_stay_private(client):
    owner, uid = login(client)
    link = challenge_link(client, owner, uid)
    public = data(client.get("/api/v1/shares/" + link["token"]))
    assert "Redis" in public["question"]
    assert "张三" not in str(public) and "阿里巴巴" not in str(public) and "13900000000" not in str(public)
    guest, _ = login(client, "challenger")
    start_path = "/api/v1/shares/" + link["token"] + "/challenges"
    result = data(client.post(start_path, headers={**guest, "Idempotency-Key": "start-challenge"}))
    sid = result["id"]
    assert client.get("/api/v1/share-challenges/" + sid, headers=owner).status_code == 404
    for number in (1, 2, 3):
        payload = {
            "round_no": number,
            "text": f"第{number}轮：我会先分析缓存和数据库不一致的来源，再比较重试与补偿方案，通过并发测试验证边界。",
        }
        response = data(
            client.post(
                f"/api/v1/share-challenges/{sid}/answers",
                headers={**guest, "Idempotency-Key": f"answer-{number}"},
                json=payload,
            )
        )
        if number < 3:
            assert len(response["rounds"]) == number + 1
    report = data(client.get("/api/v1/share-challenges/" + sid, headers=guest))
    assert report["status"] == "COMPLETED", report
    assert len(report["report"]["dimensions"]) == 6
    assert "rounds" not in data(client.get("/api/v1/shares/" + link["token"]))
    quota = data(client.get("/api/v1/question-practice/entitlements", headers=guest))
    assert quota["unlocked_count"] == 1 and quota["remaining_unlocks"] == 2


def test_help_replies_are_anonymous_but_only_the_sharer_can_read_them(client):
    owner, uid = login(client)
    row = interview(client, owner)
    link = create(
        client, owner, {"scene": "HELP", "interview_id": row["id"], "turn_id": row["current_question"]["id"]}
    )
    path = "/api/v1/shares/" + link["token"]
    payload = {
        "visitor_id": "synthetic-helper-0000000000001",
        "content": "建议先说明问题背景，再解释方案选择与取舍。",
    }
    data(client.post(path + "/replies", json=payload))
    data(client.post(path + "/replies", json=payload))
    assert "replies" not in data(client.get(path))
    assert len(data(client.get(path + "/manage", headers=owner))["replies"]) == 1
    other, _ = login(client, "not-the-helper-owner")
    assert client.get(path + "/manage", headers=other).status_code == 404
