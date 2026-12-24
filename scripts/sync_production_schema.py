"""Plan/back up the additive payment and mini-sharing migrations, then optionally apply them."""

import argparse
import io
import json
from datetime import datetime, timezone
from pathlib import Path

from alembic.config import Config
from dotenv import dotenv_values
from sqlalchemy import create_engine, inspect, text
from sqlalchemy.engine import make_url

from alembic import command
from app.db.models import Base

ROOT = Path(__file__).resolve().parents[1]
ALLOWED = {"p5e9a718bd04", "q6fa829ce15", "r7bc630ea21", "s8cd741fb32"}
NEW_TABLES = {
    "payment_transactions",
    "share_links",
    "share_visits",
    "share_conversions",
    "share_challenges",
    "share_replies",
    "wechat_identities",
    "wechat_login_requests",
}
HEAD = "s8cd741fb32"


def missing_schema(connection):
    inspector = inspect(connection)
    names = set(inspector.get_table_names())
    missing_tables = sorted(set(Base.metadata.tables) - names)
    missing_columns = {}
    for name, table in Base.metadata.tables.items():
        if name in names:
            absent = sorted(set(table.c.keys()) - {column["name"] for column in inspector.get_columns(name)})
            if absent:
                missing_columns[name] = absent
    return missing_tables, missing_columns


def synchronize(env_file, host=None, apply=False):
    env_file = Path(env_file).resolve()
    if env_file.parent != ROOT or env_file.name not in (".env.prod", ".env.production"):
        raise RuntimeError("请使用项目根目录的.env.prod或.env.production，不读取其他凭据文件")
    raw = dotenv_values(env_file).get("DATABASE_URL")
    if not raw:
        raise RuntimeError("生产配置未提供DATABASE_URL")
    url = make_url(raw)
    if url.drivername != "mysql+pymysql":
        raise RuntimeError("生产同步仅支持MySQL")
    if host:
        url = url.set(host=host)
    engine = create_engine(
        url,
        pool_pre_ping=True,
        connect_args={"connect_timeout": 10, "read_timeout": 60, "charset": "utf8mb4"},
    )
    directory = (
        ROOT
        / "var/backups"
        / ("production_schema_" + datetime.now(timezone.utc).strftime("%Y%m%dT%H%M%S%fZ"))
    )
    directory.mkdir(parents=True, mode=0o700)
    try:
        with engine.connect() as connection:
            versions = list(connection.execute(text("SELECT version_num FROM alembic_version")).scalars())
            if len(versions) != 1 or versions[0] not in ALLOWED:
                raise RuntimeError("主网迁移版本不属于本次支付/分享发布链，已停止自动变更")
            before = versions[0]
            absent, columns = missing_schema(connection)
            expected_columns = {"sms_challenges": ["context_hash"]} if before == "p5e9a718bd04" else {}
            if (columns and columns != expected_columns) or set(absent) - NEW_TABLES:
                (directory / "unexpected_drift.json").write_text(
                    json.dumps(
                        {"missing_tables": absent, "missing_columns": columns}, ensure_ascii=False, indent=2
                    )
                )
                raise RuntimeError("发现本次迁移以外的历史结构缺失，已停止，详情在备份目录")
            schema = []
            for name in sorted(inspect(connection).get_table_names()):
                quoted = engine.dialect.identifier_preparer.quote(name)
                ddl = connection.execute(text("SHOW CREATE TABLE " + quoted)).first()[1]
                schema.append(ddl + ";\n")
            schema.append("-- 原迁移版本：" + before + "\n")
            backup = directory / "before_schema.sql"
            backup.write_text("-- 仅结构备份，不含业务数据\nSET NAMES utf8mb4;\n\n" + "\n".join(schema))
            backup.chmod(0o600)
        output = io.StringIO()
        config = Config(str(ROOT / "alembic.ini"), output_buffer=output)
        config.attributes["database_url"] = url.render_as_string(hide_password=False)
        if before != HEAD:
            command.upgrade(config, before + ":" + HEAD, sql=True)
        (directory / "planned_upgrade.sql").write_text(
            output.getvalue() or "-- 主网迁移已在最新版本，无待执行DDL。\n"
        )
        receipt = {
            "host": url.host,
            "database": url.database,
            "before": before,
            "target": HEAD,
            "missing_tables": absent,
            "backup_directory": str(directory),
            "applied": False,
        }
        if apply:
            command.upgrade(config, HEAD)
            with engine.connect() as connection:
                after = connection.execute(text("SELECT version_num FROM alembic_version")).scalar_one()
                remaining, remaining_columns = missing_schema(connection)
                if after != HEAD or remaining or remaining_columns:
                    raise RuntimeError("迁移后的结构校验未通过，请查看备份目录和服务日志")
                inspector = inspect(connection)
                for name in NEW_TABLES:
                    if not inspector.get_table_comment(name).get("text") or any(
                        not c.get("comment") for c in inspector.get_columns(name)
                    ):
                        raise RuntimeError("新表的中文注释不完整：" + name)
            receipt.update(applied=True, after=after, verified_new_tables=sorted(NEW_TABLES))
        path = directory / "receipt.json"
        path.write_text(json.dumps(receipt, ensure_ascii=False, indent=2) + "\n")
        path.chmod(0o600)
        print(json.dumps(receipt, ensure_ascii=False, indent=2))
        return receipt
    finally:
        engine.dispose()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--env", default=str(ROOT / ".env.prod"))
    parser.add_argument("--host", help="从本机连接RDS时可覆盖为已授权的外网域名")
    parser.add_argument("--apply", action="store_true", help="核对并备份后应用本次两条已验证的Alembic迁移")
    args = parser.parse_args()
    synchronize(args.env, args.host, args.apply)


if __name__ == "__main__":
    main()
