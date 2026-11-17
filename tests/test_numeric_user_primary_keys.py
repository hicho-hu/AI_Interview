import hashlib
import os
import uuid
from datetime import datetime
from pathlib import Path

import pytest
from alembic.config import Config
from fastapi.testclient import TestClient
from sqlalchemy import JSON, BigInteger, Boolean, DateTime, Integer, MetaData, create_engine, inspect, text

from alembic import command
from app.core.config import Settings
from app.core.errors import BusinessError
from app.core.security import Security
from app.db.models import Base
from app.db.numeric_user_keys_v1 import REFERENCES
from app.db.user_repository import upload_storage_owner
from app.main import create_app
from app.modules.admin.security import password_hash
from app.modules.shared import dump
from app.schemas.admin import EntitlementGrant
from scripts.export_schema_sql import render_numeric_user_keys_sql
from tests.conftest import data
from tests.test_admin import PASSWORD, admin_login

ROOT = Path(__file__).parents[1]
PREVIOUS = "f5a9d2c71304"
LEGACY = "0c86f586-edc9-4031-b8c3-dc51b7a8ed8d"
OTHER_LEGACY = "27effce8-8918-4ffb-848c-12419fd99006"
PAYLOAD = {"mode": "TEXT", "quantity": 2, "reason": "迁移前已发放的测试权益"}


def seed_legacy(engine, security):
    metadata = MetaData()
    metadata.reflect(engine)
    rows = {}
    with engine.begin() as connection:
        for index, identifier in enumerate((LEGACY, OTHER_LEGACY)):
            connection.execute(
                metadata.tables["users"].insert(),
                {
                    "id": identifier,
                    "uid": 10_000_000 + index,
                    "openid_hash": identifier,
                    "nickname": "旧用户",
                    "status": "ACTIVE",
                    "credits": 3,
                    "created_at": datetime(2026, 1, index + 1),
                    "updated_at": datetime(2026, 1, index + 1),
                },
            )

        def ensure(name):
            if name in rows:
                return rows[name]["id"]
            table = metadata.tables[name]
            values = {"id": str(uuid.uuid4())}
            for column in table.c:
                if column.name in values:
                    continue
                fk = next(iter(column.foreign_keys), None)
                if fk and fk.column.table.name == "users":
                    values[column.name] = OTHER_LEGACY if column.name == "invitee_id" else LEGACY
                elif column.nullable:
                    values[column.name] = None
                elif fk:
                    values[column.name] = ensure(fk.column.table.name)
                elif column.server_default is not None:
                    continue
                elif isinstance(column.type, JSON):
                    values[column.name] = {}
                elif isinstance(column.type, DateTime):
                    values[column.name] = (
                        datetime(2030, 1, 1) if "expires" in column.name else datetime(2026, 1, 1)
                    )
                elif isinstance(column.type, Boolean):
                    values[column.name] = False
                elif isinstance(column.type, Integer):
                    values[column.name] = 1
                else:
                    values[column.name] = ("legacy-" + column.name)[: getattr(column.type, "length", None)]
            if name == "admin_users":
                values.update(
                    login_name="legacy-admin",
                    display_name="迁移验收管理员",
                    role="SUPER_ADMIN",
                    status="ACTIVE",
                    password_hash=password_hash(PASSWORD),
                )
            elif name == "media_assets":
                values.update(
                    object_key=f"ai-interview/user/{LEGACY}/incoming/{values['id']}.png",
                    status="PENDING_UPLOAD",
                    media_type="AVATAR",
                    mime_type="image/png",
                )
            elif name == "outbox_events":
                values.update(aggregate_id=LEGACY, event_type="DELETE_USER", status="SUCCEEDED")
            elif name == "usage_ledger":
                values.update(idempotency_key="welcome:" + LEGACY, usage_type="WELCOME", status="GRANTED")
            elif name in ("audit_logs", "admin_audit_logs", "admin_approval_requests"):
                values.update(resource_id=LEGACY)
            elif name == "interview_credit_balances":
                values.update(mode="TEXT")
            elif name == "user_accounts":
                values.update(auth_version=0)
            rows[name] = values
            connection.execute(table.insert(), values)
            return values["id"]

        for table, *_ in REFERENCES:
            ensure(table)
        ensure("admin_audit_logs")
        ensure("admin_approval_requests")
        connection.execute(
            metadata.tables["admin_idempotency_records"].insert(),
            {
                "id": str(uuid.uuid4()),
                "created_at": datetime(2026, 1, 1),
                "updated_at": datetime(2026, 1, 1),
                "admin_id": rows["admin_users"]["id"],
                "scope": "user:grant:direct:" + LEGACY,
                "key": "legacy-grant",
                "request_hash": hashlib.sha256(
                    dump(EntitlementGrant(**PAYLOAD).model_dump()).encode()
                ).hexdigest(),
                "response_encrypted": security.encrypt(
                    dump({"id": "old-grant", "user_id": LEGACY, "status": "GRANTED"})
                ),
            },
        )
        for key in ("invitee:" + LEGACY, f"inviter:{LEGACY}:1:1"):
            connection.execute(
                metadata.tables["usage_ledger"].insert(),
                {
                    **rows["usage_ledger"],
                    "id": str(uuid.uuid4()),
                    "idempotency_key": key,
                },
            )
        connection.execute(text("UPDATE user_uid_sequences SET next_uid=10000002 WHERE name='users'"))
    return rows


def exercise_migration(url):
    config = Config(str(ROOT / "alembic.ini"))
    config.attributes["database_url"] = url
    command.upgrade(config, PREVIOUS)
    settings = Settings(
        _env_file=None, environment="test", database_url=url, redis_url=None, task_mode="eager"
    )
    security = Security(settings)
    old_token = security.token(LEGACY)
    engine = create_engine(url)
    try:
        old_rows = seed_legacy(engine, security)
        command.upgrade(config, "head")
        command.check(config)
        inspector = inspect(engine)
        id_column = next(column for column in inspector.get_columns("users") if column["name"] == "id")
        assert isinstance(id_column["type"], BigInteger)
        with engine.connect() as connection:
            assert list(connection.execute(text("SELECT id, uid FROM users ORDER BY id"))) == [
                (10_000_000, 10_000_000),
                (10_000_001, 10_000_001),
            ]
            for table, column, *_ in REFERENCES:
                spec = next(c for c in inspector.get_columns(table) if c["name"] == column)
                assert isinstance(spec["type"], BigInteger), (table, column)
                expected = 10_000_001 if column == "invitee_id" else 10_000_000
                assert connection.execute(text(f"SELECT `{column}` FROM `{table}`")).scalars().all() == (
                    [expected] * 3 if table == "usage_ledger" else [expected]
                )
            assert connection.scalar(text("SELECT aggregate_id FROM outbox_events")) == "10000000"
            assert (
                connection.scalar(text("SELECT scope FROM admin_idempotency_records"))
                == "user:grant:direct:10000000"
            )
            assert set(connection.execute(text("SELECT idempotency_key FROM usage_ledger")).scalars()) == {
                "welcome:10000000",
                "invitee:10000000",
                "inviter:10000000:1:1",
            }
            assert (
                connection.scalar(text("SELECT object_key FROM media_assets"))
                == old_rows["media_assets"]["object_key"]
            )
        app = create_app(settings)
        with TestClient(app) as client:
            me = data(client.get("/api/v1/users/me", headers={"Authorization": "Bearer " + old_token}))
            assert me["id"] == me["uid"] == "10000000"
            assert me["storage_owner_key"] == LEGACY
            root, _ = admin_login(client, "legacy-admin")
            assert data(client.get("/api/v1/admin/users/" + LEGACY, headers=root))["id"] == "10000000"
            with app.state.runtime.db.session() as db:
                before = db.scalar(text("SELECT COUNT(*) FROM usage_ledger"))
            cached = data(
                client.post(
                    "/api/v1/admin/users/10000000/entitlements",
                    headers={
                        **root,
                        "Idempotency-Key": "legacy-grant",
                    },
                    json=PAYLOAD,
                )
            )
            assert cached["id"] == "old-grant" and cached["user_id"] == "10000000"
            with app.state.runtime.db.session() as db:
                assert upload_storage_owner(db, "10000000", old_rows["media_assets"]["object_key"]) == LEGACY
                with pytest.raises(BusinessError) as denied:
                    upload_storage_owner(db, "10000001", old_rows["media_assets"]["object_key"])
                assert denied.value.code == "MEDIA_INVALID_KEY"
            signed = data(client.post("/api/v1/auth/dev-login", json={"identity": "numeric-next"}))
            assert signed["user"]["id"] == signed["user"]["uid"] == "10000002"
            assert security.decode(signed["access_token"])["sub"] == "10000002"
            with app.state.runtime.db.session() as db:
                assert db.scalar(text("SELECT COUNT(*) FROM usage_ledger")) == before + 1
        command.downgrade(config, PREVIOUS)
        with engine.connect() as connection:
            assert connection.scalar(text("SELECT id FROM users WHERE uid=10000000")) == LEGACY
            assert connection.scalar(text("SELECT user_id FROM user_accounts")) == LEGACY
            assert (
                connection.scalar(text("SELECT scope FROM admin_idempotency_records"))
                == "user:grant:direct:" + LEGACY
            )
        command.upgrade(config, "head")
        command.check(config)
        with engine.connect() as connection:
            assert connection.scalar(text("SELECT COUNT(*) FROM users WHERE id=uid")) == 3
    finally:
        engine.dispose()


def test_numeric_user_keys_sqlite_round_trip_and_legacy_compatibility(tmp_path):
    exercise_migration(f"sqlite:///{tmp_path}/numeric-keys.db")


@pytest.mark.skipif(not os.environ.get("TEST_DATABASE_URL"), reason="requires MySQL test server")
def test_numeric_user_keys_mysql_round_trip_and_legacy_compatibility(client):
    url = client.app.state.runtime.settings.database_url
    config = Config(str(ROOT / "alembic.ini"))
    config.attributes["database_url"] = url
    command.downgrade(config, "base")
    exercise_migration(url)


def test_numeric_user_keys_sql_export_and_schema():
    assert (
        ROOT / "docs/sql/update_numeric_user_primary_keys_mysql.sql"
    ).read_text() == render_numeric_user_keys_sql()
    assert len(REFERENCES) == 20
    for table in Base.metadata.tables.values():
        for column in table.c:
            if any(fk.target_fullname == "users.id" for fk in column.foreign_keys):
                assert isinstance(column.type.impl, BigInteger)
