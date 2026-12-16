from datetime import timedelta
from pathlib import Path

from alembic.config import Config
from sqlalchemy import inspect, select, text

from alembic import command
from app.core.security import utcnow
from app.db.admin_models import AdminAudit
from app.db.models import Feedback
from app.modules.feedback.service import CATEGORIES
from scripts.export_schema_sql import render_feedback_sql
from tests.conftest import data, interview, login
from tests.test_admin import admin_login


def submit(client, headers, category="FUNCTION", content="本次页面加载出现异常，请协助排查", key="feedback-1", **extra):
    return client.post("/api/v1/feedback", headers={**headers, "Idempotency-Key": key},
                       json={"category": category, "content": content, "page_path": "/question-bank", **extra})


def test_feedback_owner_encryption_idempotency_and_validation(client):
    headers, uid = login(client, "feedback-owner")
    other, _ = login(client, "feedback-other")
    created = data(submit(client, headers), 201)
    assert created["status"] == "OPEN"
    assert data(submit(client, headers)) == created
    assert submit(client, headers, content="修改了同键请求的内容").status_code == 409
    assert data(client.get("/api/v1/feedback", headers=other))["items"] == []
    mine = data(client.get("/api/v1/feedback", headers=headers))
    assert mine["total"] == 1 and mine["items"][0]["category_label"] == "功能异常"
    assert mine["items"][0]["page_path"] == "/question-bank"
    with client.app.state.runtime.db.session() as db:
        row = db.get(Feedback, created["id"])
        assert row.user_id == uid and "页面加载" not in row.content_encrypted
    assert client.get("/api/v1/feedback").status_code == 401
    for path in ("https://external.test", "//external.test", "/login?phone=private", "/x#secret", "/bad\\path"):
        assert submit(client, headers, key=path, page_path=path).status_code == 422
    assert submit(client, headers, key="empty", content="  ").status_code == 422
    assert submit(client, headers, key="category", category="INVALID").status_code == 422
    assert submit(client, headers, key="too-long", content="字" * 3001).status_code == 422
    row = interview(client, other)
    assert submit(client, headers, key="cross-owner", interview_id=row["id"]).status_code == 404


def test_feedback_categories_and_durable_submission_limit(client):
    headers, _ = login(client, "feedback-types")
    for number, category in enumerate(CATEGORIES):
        result = data(submit(client, headers, category=category, key=str(number)))
        with client.app.state.runtime.db.session() as db:
            db.get(Feedback, result["id"]).created_at = utcnow() - timedelta(minutes=2)
    mine = data(client.get("/api/v1/feedback", headers=headers))
    assert {r["category"] for r in mine["items"]} == set(CATEGORIES)
    for number in range(5):
        data(submit(client, headers, key="rate-" + str(number)))
    assert submit(client, headers, key="rate-extra").status_code == 429
    assert submit(client, headers, key="rate-0").is_success  # A retry is not a sixth submission.


def test_feedback_admin_filters_three_states_reply_and_idempotency(client):
    owner, uid = login(client, "feedback-process")
    created = data(submit(client, owner, category="BILLING"))
    root, aid = admin_login(client)
    listing = data(client.get("/api/v1/admin/feedback?category=BILLING&status=OPEN&q=" + uid, headers=root))
    assert listing["total"] == 1 and listing["summary"]["OPEN"] == 1
    item = listing["items"][0]
    assert item["user_uid"] == uid and item["content_preview"] and "content" not in item
    detail = data(client.get("/api/v1/admin/feedback/" + created["id"], headers=root))
    assert detail["content"] == "本次页面加载出现异常，请协助排查"
    path = "/api/v1/admin/feedback/" + created["id"]
    body = {"status": "RESOLVED", "reply": "问题已定位并修复，请刷新后再次体验"}
    assert data(client.patch(path, headers=root, json=body))["status"] == "RESOLVED"
    data(client.patch(path, headers=root, json=body))
    assert client.patch(path, headers=root, json={"status": "REJECTED"}).status_code == 409
    mine = data(client.get("/api/v1/feedback", headers=owner))["items"][0]
    assert mine["status_label"] == "处理完成" and mine["reply"] == body["reply"]
    for index, status in enumerate(("REJECTED", "OPEN")):
        data(client.patch(path, headers={**root, "Idempotency-Key": f"state-{index}"}, json={"status": status}))
    mine = data(client.get("/api/v1/feedback", headers=owner))["items"][0]
    assert mine["status_label"] == "待处理" and mine["reply"] == body["reply"]
    with client.app.state.runtime.db.session() as db:
        db.get(Feedback, created["id"]).status = "IN_REVIEW"
        audits = db.scalars(select(AdminAudit).where(AdminAudit.admin_id == aid, AdminAudit.action == "FEEDBACK_STATUS_UPDATED")).all()
        assert len(audits) == 3 and all("页面加载" not in (r.reason or "") for r in audits)
    assert data(client.get("/api/v1/admin/feedback?status=OPEN", headers=root))["total"] == 1
    assert data(client.get("/api/v1/admin/feedback?category=REPORT", headers=root))["total"] == 0


def test_feedback_admin_permissions_and_deleted_owner_protection(client):
    owner, uid = login(client, "feedback-permissions")
    created = data(submit(client, owner))
    path = "/api/v1/admin/feedback/" + created["id"]
    assert client.get("/api/v1/admin/feedback", headers=owner).status_code == 401
    finance, _ = admin_login(client, "feedback-finance", "FINANCE")
    assert client.get("/api/v1/admin/feedback", headers=finance).status_code == 403
    auditor, _ = admin_login(client, "feedback-auditor", "AUDITOR")
    assert client.get(path, headers=auditor).is_success
    assert client.patch(path, headers=auditor, json={"status": "RESOLVED"}).status_code == 403
    support, _ = admin_login(client, "feedback-support", "SUPPORT")
    assert client.patch(path, headers=support, json={"status": "REJECTED"}).is_success
    data(client.delete("/api/v1/users/me/data", headers=owner))
    assert data(client.get("/api/v1/admin/feedback", headers=support))["total"] == 0
    assert client.get(path, headers=support).status_code == 404
    with client.app.state.runtime.db.session() as db:
        row = db.get(Feedback, created["id"])
        assert row.page_path is None and client.app.state.runtime.security.decrypt(row.content_encrypted) == "[已删除]"


def test_feedback_migration_roundtrip_keeps_historical_records(client):
    headers, _ = login(client, "feedback-migration")
    created = data(submit(client, headers, category="REPORT"))
    runtime = client.app.state.runtime
    cfg = Config("alembic.ini")
    cfg.attributes["database_url"] = runtime.settings.database_url
    command.downgrade(cfg, "o4d8f607ac93")
    assert "page_path" not in {c["name"] for c in inspect(runtime.db.engine).get_columns("feedback")}
    command.upgrade(cfg, "head")
    command.check(cfg)
    with runtime.db.session() as db:
        row = db.get(Feedback, created["id"])
        assert row.category == "REPORT" and row.page_path is None
        from alembic.script import ScriptDirectory

        assert db.scalar(text("SELECT version_num FROM alembic_version")) == ScriptDirectory.from_config(cfg).get_current_head()
    if runtime.db.engine.dialect.name == "mysql":
        columns = {c["name"]: c for c in inspect(runtime.db.engine).get_columns("feedback")}
        assert "不含查询参数" in columns["page_path"]["comment"]
        assert "待处理" in columns["status"]["comment"]
        assert "BILLING" in columns["category"]["comment"]


def test_feedback_incremental_sql_is_reproducible():
    sql = render_feedback_sql()
    assert sql == Path("docs/sql/update_20261213_feedback_center_mysql.sql").read_text()
    assert "page_path" in sql and "COMMENT" in sql and "p5e9a718bd04" in sql


def test_anonymous_feedback_has_no_fabricated_uid_and_cannot_read_other_records(client):
    result = data(submit(client, {}, category="ACCOUNT", key="anonymous-unique"), 201)
    assert data(submit(client, {}, category="ACCOUNT", key="anonymous-unique"))["id"] == result["id"]
    assert submit(client, {}, key="anonymous-unique", content="修改匿名反馈参数").status_code == 409
    assert client.get("/api/v1/feedback").status_code == 401
    assert submit(client, {"Authorization": "Bearer expired-or-fake"}, key="invalid-token").status_code == 401
    assert client.post("/api/v1/feedback", json={"content": "不要接受客户端伪造UID", "user_id": "10000000"}).status_code == 422
    with client.app.state.runtime.db.session() as db:
        row = db.get(Feedback, result["id"])
        assert row.user_id is None and row.ip_hash and row.submission_hash
        assert row.submission_key_hash != "anonymous-unique"
    root, _ = admin_login(client)
    item = data(client.get("/api/v1/admin/feedback", headers=root))["items"][0]
    assert item["anonymous"] and item["user_uid"] is None and item["nickname"] == "匿名用户"
    detail = data(client.get("/api/v1/admin/feedback/" + result["id"], headers=root))
    assert detail["anonymous"] and detail["content"]
    data(client.patch("/api/v1/admin/feedback/" + result["id"], headers=root, json={"status": "RESOLVED"}))
    user, _ = login(client, "anonymous-is-not-mine")
    assert data(client.get("/api/v1/feedback", headers=user))["total"] == 0
    cfg = Config("alembic.ini")
    cfg.attributes["database_url"] = client.app.state.runtime.settings.database_url
    import pytest

    with pytest.raises(RuntimeError, match="存在匿名反馈"):
        command.downgrade(cfg, "o4d8f607ac93")
    assert "page_path" in {c["name"] for c in inspect(client.app.state.runtime.db.engine).get_columns("feedback")}


def test_anonymous_submissions_are_rate_limited_and_retries_do_not_consume_more(client):
    for number in range(5):
        data(submit(client, {}, key=f"anonymous-{number}"))
    assert submit(client, {}, key="anonymous-sixth").status_code == 429
    assert submit(client, {}, key="anonymous-0").is_success
    assert client.post("/api/v1/feedback", json={"content": "匿名请求不能挂接他人面试", "interview_id": "fake"}).status_code == 401


def test_mysql_concurrent_anonymous_retry_is_one_record(client):
    from concurrent.futures import ThreadPoolExecutor

    import pytest

    if client.app.state.runtime.db.engine.dialect.name != "mysql":
        pytest.skip("并发匿名反馈验证使用MySQL真实事务与唯一索引")
    with ThreadPoolExecutor(max_workers=3) as pool:
        responses = list(pool.map(lambda _: submit(client, {}, key="concurrent-anonymous"), range(3)))
    results = [data(response, 201) for response in responses]
    assert len({row["id"] for row in results}) == 1
    with client.app.state.runtime.db.session() as db:
        assert len(db.scalars(select(Feedback)).all()) == 1
