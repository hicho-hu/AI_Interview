import subprocess
import sys
from pathlib import Path

from alembic.config import Config
from alembic.script import ScriptDirectory
from sqlalchemy import inspect, select, text

from alembic import command
from app.db.growth_models import UserAccount
from app.db.models import User
from app.db.sms_models import SMSChannel
from app.db.sms_schema_v1 import TABLES, phone_columns
from scripts.export_schema_sql import render_sms_sql
from tests.conftest import login


def test_sms_upgrade_downgrade_preserves_existing_users_and_contacts(client):
    _, uid = login(client, "pre-sms-owner")
    runtime = client.app.state.runtime
    with runtime.db.session() as db:
        db.add(UserAccount(user_id=uid, auth_version=0, phone_encrypted=runtime.security.encrypt("13800138000")))
    config = Config("alembic.ini")
    config.attributes["database_url"] = runtime.settings.database_url
    command.downgrade(config, "n3c7e5f69b82")
    assert not any(name in inspect(runtime.db.engine).get_table_names() for name in TABLES)
    command.upgrade(config, "head")
    command.check(config)
    columns = inspect(runtime.db.engine).get_columns("user_accounts")
    assert {c.name for c in phone_columns()} <= {c["name"] for c in columns}
    with runtime.db.session() as db:
        user = db.get(User, uid)
        account = db.scalar(select(UserAccount).where(UserAccount.user_id == uid))
        assert user.status == "ACTIVE" and account.login_phone_hash is None
        assert runtime.security.decrypt(account.phone_encrypted) == "13800138000"
        assert not db.get(SMSChannel, "default").enabled
        assert db.scalar(text("SELECT version_num FROM alembic_version")) == ScriptDirectory.from_config(config).get_current_head()
    if runtime.db.engine.dialect.name == "mysql":
        inspector = inspect(runtime.db.engine)
        for name in TABLES:
            assert inspector.get_table_comment(name)["text"]
            assert all(c["comment"] for c in inspector.get_columns(name))


def test_sms_incremental_sql_is_reproducible_and_has_no_credentials():
    sql = render_sms_sql()
    assert sql == Path("docs/sql/update_20261213_sms_accounts_mysql.sql").read_text()
    assert "CREATE TABLE sms_channels" in sql and "CREATE TABLE sms_challenges" in sql
    assert "COMMENT" in sql and "login_phone_hash" in sql
    assert "AccessKeyId=" not in sql and "AccessKeySecret=" not in sql


def test_sms_setup_cli_can_start_without_touching_a_database():
    result = subprocess.run([sys.executable, "-B", "-m", "scripts.setup_sms", "--help"],
                            capture_output=True, text=True, timeout=20)
    assert result.returncode == 0 and "--enable" in result.stdout
