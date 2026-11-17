import os
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

import pytest
from alembic.config import Config
from sqlalchemy import create_engine, inspect, select, text
from sqlalchemy.exc import IntegrityError

from alembic import command
from app.db.models import User
from app.db.user_repository import numeric_uid
from scripts.export_schema_sql import render_user_uids_sql
from tests.conftest import data, interview, job, login
from tests.test_admin import admin_login
from tests.test_email_accounts import PASSWORD, register_email

ROOT = Path(__file__).parents[1]
PREVIOUS = "e913c5ab7d20"


def test_uid_registration_repeat_login_and_ownership(client):
    headers, internal_id = login(client)
    first = data(client.get("/api/v1/users/me", headers=headers))
    assert first["uid"] == "10000000"
    assert first["id"] == internal_id
    repeated, _ = login(client)
    assert data(client.get("/api/v1/users/me", headers=repeated))["uid"] == first["uid"]
    other, _ = login(client, "other-user")
    assert data(client.get("/api/v1/users/me", headers=other))["uid"] == "10000001"
    email_headers, registration, body = register_email(client)
    assert registration["user"]["uid"] == "10000002"
    assert client.post("/api/v1/auth/email-register", json=body).status_code == 409
    signed = data(
        client.post(
            "/api/v1/auth/email-login",
            json={"email": body["email"], "password": PASSWORD},
        )
    )
    assert signed["user"]["uid"] == registration["user"]["uid"]
    assert data(client.get("/api/v1/users/me", headers=email_headers))["uid"] == "10000002"
    next_headers, _ = login(client, "next-user")
    assert data(client.get("/api/v1/users/me", headers=next_headers))["uid"] == "10000003"
    own_job = job(client, headers)
    assert client.get("/api/v1/job-profiles/" + own_job, headers=other).status_code == 404
    assert client.get("/api/v1/admin/users/10000000", headers=other).status_code == 401


def test_admin_uid_lookup_search_and_alias_idempotency(client):
    headers, internal_id = login(client)
    user = data(client.get("/api/v1/users/me", headers=headers))
    uid = user["uid"]
    root, _ = admin_login(client)
    listing = data(client.get("/api/v1/admin/users?q=" + uid, headers=root))
    assert listing["total"] == 1 and listing["items"][0]["id"] == internal_id
    detail = data(client.get("/api/v1/admin/users/" + uid, headers=root))
    assert detail["uid"] == uid and detail["id"] == internal_id
    payload = {"quantity": 2, "mode": "TEXT", "reason": "核验数字编号补发权益"}
    granted = data(client.post(f"/api/v1/admin/users/{uid}/entitlements", headers=root, json=payload))
    repeated = data(
        client.post(
            f"/api/v1/admin/users/{internal_id}/entitlements",
            headers=root,
            json=payload,
        )
    )
    assert granted == repeated and granted["user_uid"] == uid
    assert data(client.get("/api/v1/users/me", headers=headers))["interview_credits"]["TEXT"] == 2
    iid = interview(client, headers)
    items = data(client.get("/api/v1/admin/interviews?q=" + uid, headers=root))["items"]
    assert [row["id"] for row in items] == [iid["id"]]
    assert items[0]["user_uid"] == uid
    assert data(client.get("/api/v1/admin/interviews/" + iid["id"], headers=root))["user_uid"] == uid
    order = data(
        client.post(
            "/api/v1/billing/orders",
            headers={**headers, "Idempotency-Key": "uid-order"},
            json={"product_code": "SINGLE"},
        )
    )
    orders = data(client.get("/api/v1/admin/orders?q=" + uid, headers=root))
    assert orders["total"] == 1 and orders["items"][0]["id"] == order["id"]
    assert orders["items"][0]["user_uid"] == uid
    audit = data(client.get("/api/v1/admin/audit-logs?q=" + uid, headers=root))
    assert audit["total"] >= 1
    assert all(row["resource_uid"] == uid for row in audit["items"])
    business_audit = data(client.get("/api/v1/admin/business-audit-logs", headers=root))
    assert all(row["user_uid"] == uid for row in business_audit["items"])
    freeze = {"status": "FROZEN", "reason": "核验数字编号冻结账户"}
    frozen = data(client.patch(f"/api/v1/admin/users/{uid}/status", headers=root, json=freeze))
    assert frozen["uid"] == uid
    assert (
        data(
            client.patch(
                f"/api/v1/admin/users/{internal_id}/status",
                headers=root,
                json=freeze,
            )
        )
        == frozen
    )
    assert client.get("/api/v1/users/me", headers=headers).status_code == 401
    for invalid in ("9999999", "010000000", "99999999999999999999", "１０００００００"):
        assert client.get("/api/v1/admin/users/" + invalid, headers=root).status_code == 404


def test_uid_concurrency_rollback_and_deleted_number_is_not_reused(client):
    rt = client.app.state.runtime

    def create(index):
        with rt.db.session() as db:
            user = User(openid_hash=f"uid-concurrent-{index}")
            db.add(user)
            db.flush()
            return user.uid

    with ThreadPoolExecutor(max_workers=6) as executor:
        allocated = sorted(executor.map(create, range(12)))
    assert allocated == list(range(10_000_000, 10_000_012))
    with pytest.raises(RuntimeError, match="rollback"):
        with rt.db.session() as db:
            user = User(openid_hash="uid-rollback")
            db.add(user)
            db.flush()
            assert user.uid == 10_000_012
            raise RuntimeError("rollback")
    assert create(12) == 10_000_012
    with rt.db.session() as db:
        db.delete(db.scalar(select(User).where(User.uid == 10_000_012)))
    assert create(13) == 10_000_013
    with pytest.raises(IntegrityError):
        with rt.db.session() as db:
            db.add(User(id="10000000", openid_hash="uid-duplicate", uid=10_000_000))
            db.flush()


def assert_backfill_round_trip(url):
    config = Config(str(ROOT / "alembic.ini"))
    config.attributes["database_url"] = url
    engine = create_engine(url)
    try:
        command.upgrade(config, PREVIOUS)
        with engine.begin() as connection:
            for identifier, created in (
                ("z-first", "2026-01-01 00:00:00"),
                ("a-second", "2026-01-02 00:00:00"),
            ):
                connection.execute(
                    text(
                        "INSERT INTO users (id, openid_hash, nickname, status, credits, created_at, updated_at) "
                        "VALUES (:id, :id, '旧用户', 'ACTIVE', 3, :created, :created)"
                    ),
                    {"id": identifier, "created": created},
                )
            connection.execute(
                text(
                    "INSERT INTO user_consents (id, user_id, consent_type, policy_version, created_at, updated_at) "
                    "VALUES ('old-consent', 'z-first', 'PRIVACY', '1.0', '2026-01-01', '2026-01-01')"
                )
            )
        command.upgrade(config, "f5a9d2c71304")
        with engine.connect() as connection:
            assert list(connection.execute(text("SELECT id, uid FROM users ORDER BY uid"))) == [
                ("z-first", 10_000_000),
                ("a-second", 10_000_001),
            ]
            assert (
                connection.scalar(text("SELECT next_uid FROM user_uid_sequences WHERE name='users'"))
                == 10_000_002
            )
            assert (
                connection.scalar(text("SELECT user_id FROM user_consents WHERE id='old-consent'"))
                == "z-first"
            )
        command.upgrade(config, "head")
        with engine.connect() as connection:
            assert list(connection.execute(text("SELECT id, uid FROM users ORDER BY uid"))) == [
                (10_000_000, 10_000_000),
                (10_000_001, 10_000_001),
            ]
        command.check(config)
        command.downgrade(config, PREVIOUS)
        assert "uid" not in {c["name"] for c in inspect(engine).get_columns("users")}
        with engine.connect() as connection:
            assert connection.scalar(text("SELECT COUNT(*) FROM users")) == 2
            assert (
                connection.scalar(text("SELECT user_id FROM user_consents WHERE id='old-consent'"))
                == "z-first"
            )
        command.upgrade(config, "head")
        with engine.connect() as connection:
            assert connection.scalar(text("SELECT uid FROM users WHERE id=10000000")) == 10_000_000
    finally:
        engine.dispose()


def test_uid_backfill_sqlite_upgrade_downgrade(tmp_path):
    assert_backfill_round_trip(f"sqlite:///{tmp_path}/uids.db")


@pytest.mark.skipif(not os.environ.get("TEST_DATABASE_URL"), reason="requires MySQL test server")
def test_uid_backfill_mysql_upgrade_downgrade(client):
    config = Config(str(ROOT / "alembic.ini"))
    url = client.app.state.runtime.settings.database_url
    config.attributes["database_url"] = url
    command.downgrade(config, PREVIOUS)
    assert_backfill_round_trip(url)


def test_uid_incremental_sql_export_is_reproducible():
    exported = render_user_uids_sql()
    assert (ROOT / "docs/sql/update_numeric_user_uids_mysql.sql").read_text() == exported
    assert "ROW_NUMBER() OVER (ORDER BY created_at, id)" in exported
    assert "CREATE UNIQUE INDEX ux_users_uid" in exported
    assert "FOREIGN_KEY_CHECKS" not in exported
    assert numeric_uid("100000000") == 100_000_000
    assert numeric_uid("9223372036854775808") is None
