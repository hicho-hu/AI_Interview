from sqlalchemy import select

from app.core.ai_disclosure import AI_CONTENT_NOTICE
from app.db import share_repository
from app.db.models import Report
from app.modules.shared import Service
from tests.conftest import data, interview, login


def test_historical_report_is_labelled_on_read_without_rewriting_or_leaking_another_owner(client):
    owner, uid = login(client)
    other, _ = login(client, "ai-disclosure-other")
    meeting = interview(client, owner)
    runtime = client.app.state.runtime
    original = {"disclaimer": "历史报告仅供训练参考", "recommendations": ["补充验证方法"]}
    with runtime.db.session() as db:
        row = Report(
            interview_id=meeting["id"],
            report_version=1,
            model_name="mock",
            prompt_version="1.0",
            content_encrypted=Service(runtime, db, uid).encrypt_json(original),
        )
        db.add(row)
        db.flush()
        report_id = row.id
        encrypted = row.content_encrypted
    path = f"/api/v1/interviews/{meeting['id']}/report"
    assert client.get(path, headers=other).status_code == 404
    first = data(client.get(path, headers=owner))["report"]
    assert first["ai_notice"] == AI_CONTENT_NOTICE
    assert AI_CONTENT_NOTICE in first["disclaimer"] and "历史报告" in first["disclaimer"]
    assert first == data(client.get(path, headers=owner))["report"]
    with runtime.db.session() as db:
        assert db.get(Report, report_id).content_encrypted == encrypted


def test_legacy_public_share_keeps_ai_label_without_changing_the_snapshot_or_signup_offer(client):
    owner, _ = login(client)
    created = data(
        client.post(
            "/api/v1/shares",
            headers={**owner, "Idempotency-Key": "disclosure-share"},
            json={"scene": "INVITE"},
        )
    )
    runtime = client.app.state.runtime
    with runtime.db.session() as db:
        table = share_repository.table("share_links")
        row = db.execute(select(table).where(table.c.token == created["token"])).mappings().one()
        old = Service(runtime, db).decrypt_json(row["snapshot_encrypted"])
        old.pop("ai_notice", None)
        old["disclaimer"] = "训练评分仅供参考，不代表录用概率。"
        encrypted = Service(runtime, db).encrypt_json(old)
        db.execute(table.update().where(table.c.id == row["id"]).values(snapshot_encrypted=encrypted))
    public = data(client.get("/api/v1/shares/" + created["token"]))
    assert public["ai_notice"] == AI_CONTENT_NOTICE and AI_CONTENT_NOTICE in public["disclaimer"]
    assert public["title"].startswith("注册送3次通用面试权益")
    assert not {"user_id", "source_id", "snapshot_encrypted"} & set(public)
    with runtime.db.session() as db:
        assert (
            db.scalar(select(table.c.snapshot_encrypted).where(table.c.token == created["token"]))
            == encrypted
        )
