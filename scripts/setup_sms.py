"""Sync approved Aliyun templates into versioned project mappings; optionally enable SMS."""

import argparse
import json
from pathlib import Path

from sqlalchemy import select

from app.core.errors import BusinessError
from app.core.security import utcnow
from app.db import product_repository
from app.db.models import Base
from app.modules.messaging.management import SMSManagementService
from app.modules.question_catalog_repair import sql_values, statement_sql
from app.runtime import Runtime


def apply(runtime, enable=False, output_dir=None):
    output = Path(output_dir or Path("var/run/sms") / utcnow().strftime("%Y%m%dT%H%M%SZ"))
    output.mkdir(parents=True, exist_ok=True)
    tables = {name: Base.metadata.tables[name] for name in ("sms_channels", "sms_template_configs")}
    with runtime.db.session() as db:
        admin = product_repository.operator(db)
        if not admin:
            raise BusinessError("ADMIN_REQUIRED", "请先初始化启用的超级管理员", 409)
        before = {name: [dict(r) for r in db.execute(select(table)).mappings()] for name, table in tables.items()}
        service = SMSManagementService(runtime, db, admin)
        result = service.sync("按用户指令同步已审核签名和五类验证码模板")
        if enable:
            result = service.enable(True, "按用户指令启用已审核短信账号业务")
        after = {name: [dict(r) for r in db.execute(select(table)).mappings()] for name, table in tables.items()}
        statements = []
        for name, rows in after.items():
            old = {r["id"]: r for r in before[name]}
            for row in rows:
                table = tables[name]
                if row["id"] not in old:
                    statements.append(statement_sql(table.insert().prefix_with("IGNORE").values(**sql_values(row))))
                elif row != old[row["id"]]:
                    statements.append(statement_sql(table.update().where(table.c.id == row["id"]).values(**sql_values({k:v for k,v in row.items() if k!='id'}))))
        (output / "before.json").write_text(json.dumps(before, ensure_ascii=False, indent=2, default=str) + "\n")
        (output / "applied_sms_config_mysql.sql").write_text("-- 此环境已执行的短信配置快照；引用本环境管理员和配置ID，不直接跨环境重放。\nSET NAMES utf8mb4;\nSTART TRANSACTION;\n" + "\n".join(statements) + "\nCOMMIT;\n")
    (output / "result.json").write_text(json.dumps(result, ensure_ascii=False, indent=2, default=str) + "\n")
    return {"output_dir": str(output), "enabled": result["enabled"],
            "purposes": [{key:r.get(key) for key in ("purpose", "template_code", "sign_name", "version", "available")} for r in result["purposes"]]}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--apply", action="store_true", help="只读查询阿里云并在本库保存用途配置")
    parser.add_argument("--enable", action="store_true", help="同时开启已验证的短信通道")
    parser.add_argument("--output-dir", type=Path)
    args = parser.parse_args()
    runtime = Runtime()
    try:
        if args.apply:
            result = apply(runtime, args.enable, args.output_dir)
        else:
            with runtime.db.session() as db:
                result = SMSManagementService(runtime, db).view()
        print(json.dumps(result, ensure_ascii=False, indent=2, default=str))
    finally:
        runtime.db.engine.dispose()


if __name__ == "__main__":
    main()
