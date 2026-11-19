import json
import os
import ssl
from pathlib import Path
from uuid import uuid4

import httpx
import pytest
from alembic.config import Config
from fastapi.testclient import TestClient
from sqlalchemy import create_engine, delete, func, inspect, select, text
from sqlalchemy.engine import make_url

from alembic import command
from app.core.config import Settings
from app.core.errors import BusinessError
from app.db import question_sync_repository as repo
from app.main import create_app
from app.modules.question_bank import QuestionBankService
from app.modules.question_sync import MAX_BATCH_BYTES, QuestionSyncSender
from app.providers.question_sync import endpoint_url, send_batch
from app.schemas.question_sync import SyncBatch, digest
from scripts.export_schema_sql import render_question_sync_sql
from tests.test_question_bank import source_payload

TOKEN = "synthetic-sync-test-key-" + "a" * 40
CLIENT = "test-collector"


@pytest.fixture
def cloud(tmp_path):
    url = f"sqlite:///{tmp_path}/cloud.db"
    admin_engine, database_name = None, None
    if os.environ.get("TEST_DATABASE_URL"):
        target = make_url(os.environ["TEST_DATABASE_URL"])
        database_name = "ai_interview_test_" + uuid4().hex
        admin_engine = create_engine(target, isolation_level="AUTOCOMMIT")
        with admin_engine.connect() as db:
            db.execute(
                text(f"CREATE DATABASE `{database_name}` CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_bin")
            )
        url = target.set(database=database_name).render_as_string(hide_password=False)
    settings = Settings(
        _env_file=None,
        environment="test",
        database_url=url,
        storage_path=tmp_path / "cloud-objects",
        redis_url=None,
        task_mode="eager",
        rate_limit_per_minute=10000,
        question_sync_receive_keys={CLIENT: TOKEN},
    )
    config = Config("alembic.ini")
    config.attributes["database_url"] = settings.database_url
    try:
        command.upgrade(config, "head")
        with TestClient(create_app(settings)) as client:
            yield client
    finally:
        if admin_engine:
            assert database_name.startswith("ai_interview_test_") and len(database_name) == 50
            with admin_engine.connect() as db:
                db.execute(text(f"DROP DATABASE `{database_name}`"))
            admin_engine.dispose()


def seed(rt):
    with rt.db.session() as db:
        bank = QuestionBankService(db)
        source = bank.add_source(
            source_payload(include_json={"company_labels": ["阿里巴巴"], "position_codes": ["TEST_ENGINEER"]})
        )
        bank._github_license = lambda _: "MIT"
        bank._github_records = lambda _: (
            [
                {
                    "text": "### 如何使用Python设计接口自动化测试？",
                    "path": "测试面经.md",
                    "url": "https://github.com/example/interview-questions/blob/main/test.md",
                    "revision": "a" * 40,
                }
            ],
            {},
        )
        assert bank.crawl_source(source, "MANUAL")["created_count"] == 1
        db.execute(bank.items.update().values(review_status="APPROVED"))
        question = bank.list_items()[0]
    rt.settings.question_sync_enabled = True
    rt.settings.question_sync_url = "https://cloud.example.com/api"
    rt.settings.question_sync_client_id = CLIENT
    rt.settings.question_sync_token = TOKEN
    rt.settings.question_sync_batch_size = 100
    return source, question


def headers():
    return {"Authorization": "Bearer " + TOKEN, "X-Question-Sync-Client": CLIENT}


def deliver(cloud, payload, client_id=CLIENT, token=TOKEN):
    response = cloud.post(
        "/api/v1/question-sync/batches",
        json=payload,
        headers={"Authorization": "Bearer " + token, "X-Question-Sync-Client": client_id},
    )
    assert response.status_code == 200, response.text
    return response.json()["data"]


def payload(rt):
    with rt.db.session() as db:
        return SyncBatch(batch_id=str(uuid4()), records=repo.snapshots(db)).model_dump()


def test_double_database_delivery_deduplicates_and_maps_different_ids(client, cloud, monkeypatch):
    rt = client.app.state.runtime
    source, question = seed(rt)
    with cloud.app.state.runtime.db.session() as db:
        company = dict(repo.find(db, "interview_companies", code="ALIBABA"))
        db.execute(
            delete(repo.table("interview_companies")).where(
                repo.table("interview_companies").c.id == company["id"]
            )
        )
        company["id"] = str(uuid4())
        db.execute(repo.table("interview_companies").insert().values(**company))
    monkeypatch.setattr("app.modules.question_sync.send_batch", lambda _s, _url, p: deliver(cloud, p))
    sender = QuestionSyncSender(rt)
    assert sender.run_once(force=True)["status"] == "ACKED"
    assert sender.run_once(force=True)["status"] == "UP_TO_DATE"
    with cloud.app.state.runtime.db.session() as db:
        remote_source = repo.source(db, source["source_url_hash"])
        remote_question = repo.find(db, "question_items", normalized_hash=question["normalized_hash"])
        assert remote_source["id"] != source["id"] and not remote_source["enabled"]
        assert remote_question["id"] != question["id"] and remote_question["source_id"] == remote_source["id"]
        assert remote_question["review_status"] == "PENDING"
        assert remote_question["position_codes_json"] == ["TEST_ENGINEER"]
        assert remote_question["company_labels_json"] == ["阿里巴巴"]
        link = repo.find(db, "question_company_links", question_id=remote_question["id"])
        assert link["company_id"] == company["id"]
        assert db.scalar(select(func.count()).select_from(repo.table("question_items"))) == 1
    assert sender.status()["pending_entities"] == 0


def test_lost_ack_replays_frozen_batch_and_catches_changes_during_retry(client, cloud, monkeypatch):
    rt = client.app.state.runtime
    _, question = seed(rt)
    sent = []

    def transport(_settings, _url, p):
        sent.append(p)
        result = deliver(cloud, p)
        if len(sent) == 1:
            raise BusinessError("SYNC_NETWORK_ERROR", "synthetic lost ack", 503)
        return result

    monkeypatch.setattr("app.modules.question_sync.send_batch", transport)
    sender = QuestionSyncSender(rt)
    assert sender.run_once(force=True)["status"] == "RETRYING"
    assert sender.status()["confirmed_entities"] == 0
    with rt.db.session() as db:
        repo.update(db, "question_items", question["id"], frequency_score=75)
    assert sender.run_once(force=True)["status"] == "ACKED"
    assert sent[0] == sent[1]
    assert sender.status()["pending_entities"] == 1
    assert sender.run_once(force=True)["status"] == "ACKED"
    with cloud.app.state.runtime.db.session() as db:
        assert (
            repo.find(db, "question_items", normalized_hash=question["normalized_hash"])["frequency_score"]
            == 75
        )
        assert db.scalar(select(func.count()).select_from(repo.table("question_items"))) == 1
        assert db.scalar(select(func.count()).select_from(repo.table("question_sync_receipts"))) == 2


def test_cloud_manual_edits_and_reviews_are_never_overwritten(client, cloud, monkeypatch):
    rt = client.app.state.runtime
    _, question = seed(rt)
    monkeypatch.setattr("app.modules.question_sync.send_batch", lambda _s, _url, p: deliver(cloud, p))
    sender = QuestionSyncSender(rt)
    assert sender.run_once(force=True)["status"] == "ACKED"
    with cloud.app.state.runtime.db.session() as db:
        remote = repo.find(db, "question_items", normalized_hash=question["normalized_hash"])
        repo.update(
            db,
            "question_items",
            remote["id"],
            reference_answer="云端人工维护的讲解",
            review_status="APPROVED",
            status="RESTRICTED",
        )
    with rt.db.session() as db:
        repo.update(db, "question_items", question["id"], frequency_score=99)
    result = sender.run_once(force=True)
    assert result["status"] == "ACKED" and result["conflict"] == 1
    with cloud.app.state.runtime.db.session() as db:
        remote = repo.find(db, "question_items", normalized_hash=question["normalized_hash"])
        assert remote["reference_answer"] == "云端人工维护的讲解"
        assert remote["review_status"] == "APPROVED" and remote["status"] == "RESTRICTED"
        assert remote["frequency_score"] == 50
    assert sender.status()["conflict_entities"] == 1
    assert sender.run_once(force=True)["status"] == "UP_TO_DATE"


def test_association_removals_sync_even_without_question_timestamp_change(client, cloud, monkeypatch):
    rt = client.app.state.runtime
    _, question = seed(rt)
    monkeypatch.setattr("app.modules.question_sync.send_batch", lambda _s, _url, p: deliver(cloud, p))
    sender = QuestionSyncSender(rt)
    sender.run_once(force=True)
    with rt.db.session() as db:
        links = repo.table("question_position_links")
        db.execute(delete(links).where(links.c.question_id == question["id"]))
    assert sender.run_once(force=True)["status"] == "ACKED"
    with cloud.app.state.runtime.db.session() as db:
        row = repo.find(db, "question_items", normalized_hash=question["normalized_hash"])
        assert row["position_codes_json"] == []


def test_cloud_preexisting_questions_and_sources_are_preserved(client, cloud):
    _, local = seed(client.app.state.runtime)
    remote_source, remote_question = seed(cloud.app.state.runtime)
    with cloud.app.state.runtime.db.session() as db:
        repo.update(
            db, "question_items", remote_question["id"], reference_answer="云端已有答案", status="RESTRICTED"
        )
        repo.update(db, "question_sources", remote_source["id"], commercial_allowed=False)
    receipt = deliver(cloud, payload(client.app.state.runtime))
    assert all(r["status"] == "PRESERVED" for r in receipt["results"])
    with cloud.app.state.runtime.db.session() as db:
        row = repo.find(db, "question_items", normalized_hash=local["normalized_hash"])
        assert (
            row["id"] == remote_question["id"]
            and row["reference_answer"] == "云端已有答案"
            and row["status"] == "RESTRICTED"
        )


def test_receiver_auth_batch_identity_and_client_scope(client, cloud):
    seed(client.app.state.runtime)
    batch = payload(client.app.state.runtime)
    assert cloud.post("/api/v1/question-sync/batches", json=batch).status_code == 401
    assert (
        cloud.post(
            "/api/v1/question-sync/batches",
            json=batch,
            headers={**headers(), "X-Question-Sync-Client": "unknown"},
        ).status_code
        == 401
    )
    first = deliver(cloud, batch)
    assert first == deliver(cloud, batch)
    assert cloud.get("/api/v1/question-sync/status").status_code == 401
    summary = cloud.get("/api/v1/question-sync/status", headers=headers()).json()["data"]
    assert summary["received_batches"] == 1 and summary["managed_questions"] == 1
    changed = json.loads(json.dumps(batch))
    changed["records"][0]["data"]["name"] = "同批次篡改内容"
    assert cloud.post("/api/v1/question-sync/batches", json=changed, headers=headers()).status_code == 409
    cloud.app.state.runtime.settings.question_sync_receive_keys["other-client"] = TOKEN
    batch["batch_id"] = str(uuid4())
    other = deliver(cloud, batch, "other-client")
    assert any(r["status"] == "CONFLICT" for r in other["results"])


def test_whitelist_rejects_user_fields_and_checks_hash_and_size(client, cloud):
    seed(client.app.state.runtime)
    original = payload(client.app.state.runtime)
    assert not any(
        word in json.dumps(original)
        for word in ("cursor_json", "include_json", "user_id", "password", "token")
    )
    for alteration in ("unknown", "hash"):
        batch = json.loads(json.dumps(original))
        if alteration == "unknown":
            batch["records"][0]["data"]["user_id"] = "10000001"
        else:
            record = next(r for r in batch["records"] if r["kind"] == "QUESTION")
            record["data"]["question_text"] = "哈希不一致的改写题目内容？"
        assert cloud.post("/api/v1/question-sync/batches", json=batch, headers=headers()).status_code == 422
    assert (
        cloud.post(
            "/api/v1/question-sync/batches", content=b"x" * (MAX_BATCH_BYTES + 1), headers=headers()
        ).status_code
        == 413
    )


def test_wrong_or_partial_receipt_does_not_advance_local_progress(client, monkeypatch):
    rt = client.app.state.runtime
    seed(rt)
    monkeypatch.setattr(
        "app.modules.question_sync.send_batch",
        lambda _s, _url, p: {"batch_id": p["batch_id"], "request_hash": digest(p), "results": []},
    )
    sender = QuestionSyncSender(rt)
    result = sender.run_once(force=True)
    assert result["status"] == "RETRYING" and result["error_code"] == "SYNC_RECEIPT_MISMATCH"
    assert sender.status()["confirmed_entities"] == 0
    assert sender.run_once()["status"] == "NOT_DUE"


def test_receiver_transaction_rolls_back_receipt_and_data_together(client, cloud, monkeypatch):
    seed(client.app.state.runtime)
    batch = payload(client.app.state.runtime)
    actual = repo.apply_record

    def interrupted(db, record, existing=None):
        if record["kind"] == "QUESTION":
            raise RuntimeError("synthetic write interruption")
        return actual(db, record, existing)

    monkeypatch.setattr(repo, "apply_record", interrupted)
    assert cloud.post("/api/v1/question-sync/batches", json=batch, headers=headers()).status_code == 500
    with cloud.app.state.runtime.db.session() as db:
        assert db.scalar(select(func.count()).select_from(repo.table("question_sync_receipts"))) == 0
        assert db.scalar(select(func.count()).select_from(repo.table("question_sources"))) == 0
    monkeypatch.setattr(repo, "apply_record", actual)
    assert deliver(cloud, batch)["batch_id"] == batch["batch_id"]


def test_cloud_filters_english_and_respects_auto_approval_configuration(client, cloud):
    rt = client.app.state.runtime
    seed(rt)
    batch = payload(rt)
    from app.modules.question_bank import hash_text

    record = next(r for r in batch["records"] if r["kind"] == "QUESTION")
    record["data"].update(question_text="How do you design automated API tests?", language="en")
    record["data"]["normalized_hash"] = hash_text(record["data"]["question_text"])
    # Metadata must refer to the same altered synthetic question.
    for entry in batch["records"]:
        if entry["kind"] == "ENTRY":
            entry["data"]["question_hash"] = record["data"]["normalized_hash"]
    cloud.app.state.runtime.settings.question_sync_auto_approve = True
    deliver(cloud, batch)
    with cloud.app.state.runtime.db.session() as db:
        row = repo.find(db, "question_items", normalized_hash=record["data"]["normalized_hash"])
        assert row["status"] == "RESTRICTED" and row["review_status"] == "APPROVED"


def test_batch_boundaries_preserve_dependency_order(client, cloud, monkeypatch):
    rt = client.app.state.runtime
    seed(rt)
    rt.settings.question_sync_batch_size = 3
    monkeypatch.setattr("app.modules.question_sync.send_batch", lambda _s, _url, p: deliver(cloud, p))
    sender = QuestionSyncSender(rt)
    for _ in range(15):
        result = sender.run_once(force=True)
        if result["status"] == "UP_TO_DATE":
            break
        assert result["status"] == "ACKED" and result["conflict"] == 0
    else:
        pytest.fail("dependency batches did not finish")
    with cloud.app.state.runtime.db.session() as db:
        assert db.scalar(select(func.count()).select_from(repo.table("question_items"))) == 1


def test_source_sync_lease_prevents_overlapping_senders(client, monkeypatch):
    rt = client.app.state.runtime
    seed(rt)
    sender = QuestionSyncSender(rt)
    target = sender.configure()
    from datetime import timedelta

    from app.core.security import utcnow

    with rt.db.session() as db:
        repo.update(
            db,
            "question_sync_targets",
            target["id"],
            lease_token=str(uuid4()),
            lease_until=utcnow() + timedelta(minutes=2),
        )
    monkeypatch.setattr(
        "app.modules.question_sync.send_batch", lambda *_: pytest.fail("lease must prevent network call")
    )
    assert sender.run_once(force=True)["status"] == "ALREADY_RUNNING"


@pytest.mark.parametrize(
    "url",
    [
        "http://cloud.example.com/api",
        "https://user:secret@cloud.example.com/api",
        "https://cloud.example.com/api?token=secret",
    ],
)
def test_sender_disallows_insecure_or_credential_bearing_urls(url):
    with pytest.raises(BusinessError):
        endpoint_url(url, "production")


def test_https_transport_does_not_forward_token_to_redirect(monkeypatch):
    calls = []
    actual = httpx.Client

    def response(request):
        calls.append(request)
        return httpx.Response(302, headers={"location": "https://untrusted.example.com"})

    def client(**kwargs):
        assert (
            isinstance(kwargs["verify"], ssl.SSLContext) and kwargs["verify"].verify_mode == ssl.CERT_REQUIRED
        )
        return actual(transport=httpx.MockTransport(response), **kwargs)

    monkeypatch.setattr(httpx, "Client", client)
    settings = Settings(_env_file=None, question_sync_token=TOKEN, question_sync_client_id=CLIENT)
    with pytest.raises(BusinessError, match="云端尚未确认"):
        send_batch(settings, "https://cloud.example.com/api/v1/question-sync/batches", {})
    assert len(calls) == 1
    assert calls[0].headers["Authorization"] == "Bearer " + TOKEN


def test_sync_migration_roundtrip_and_mysql_export(client):
    rt = client.app.state.runtime
    _, question = seed(rt)
    config = Config("alembic.ini")
    config.attributes["database_url"] = rt.settings.database_url
    names = {name for name in repo.Base.metadata.tables if name.startswith("question_sync_")}
    assert len(names) == 5
    command.downgrade(config, "l1a5c3d47960")
    assert not names.intersection(inspect(rt.db.engine).get_table_names())
    command.upgrade(config, "head")
    assert names.issubset(inspect(rt.db.engine).get_table_names())
    command.check(config)
    with rt.db.session() as db:
        assert (
            repo.find(db, "question_items", normalized_hash=question["normalized_hash"])["question_text"]
            == question["question_text"]
        )
    sql = render_question_sync_sql()
    assert sql.count("CREATE TABLE ") == 5 and "m2b6d4e58a71" in sql
    assert Path("docs/sql/update_20261119_question_sync_mysql.sql").read_text() == sql


def test_setup_keeps_business_connections_and_existing_cloud_review_choice(tmp_path, monkeypatch):
    from dotenv import dotenv_values

    from scripts import sync_questions

    monkeypatch.chdir(tmp_path)
    monkeypatch.setattr(sync_questions, "ROOT", tmp_path)
    monkeypatch.setattr(sync_questions, "Settings", lambda: Settings(_env_file=None))
    (tmp_path / ".env").write_text("DATABASE_URL=local-sentinel\nSECRET_KEY=local-business-secret\n")
    (tmp_path / ".env.dev").write_text("DATABASE_URL=local-sentinel\n")
    (tmp_path / ".env.prod").write_text(
        "DATABASE_URL=cloud-sentinel\nSECRET_KEY=cloud-business-secret\nQUESTION_SYNC_AUTO_APPROVE=false\n"
    )
    result = sync_questions.setup("https://121.41.206.87/api")
    local, cloud_config = dotenv_values(tmp_path / ".env"), dotenv_values(tmp_path / ".env.prod")
    assert local["DATABASE_URL"] == "local-sentinel" and cloud_config["DATABASE_URL"] == "cloud-sentinel"
    assert (
        local["SECRET_KEY"] == "local-business-secret"
        and cloud_config["SECRET_KEY"] == "cloud-business-secret"
    )
    assert cloud_config["QUESTION_SYNC_AUTO_APPROVE"] == "false"
    assert (
        json.loads(cloud_config["QUESTION_SYNC_RECEIVE_KEYS"])["local-question-collector"]
        == local["QUESTION_SYNC_TOKEN"]
    )
    assert Path(result["receiver_config"]).stat().st_mode & 0o777 == 0o600
