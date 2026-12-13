"""Preview or publish just the 9.9-yuan newcomer trial; export its local SQL receipt."""

import argparse
import json
from pathlib import Path

from sqlalchemy import select

from app.core.security import utcnow
from app.db.models import Base
from app.modules.billing.catalog import default_catalog
from app.modules.billing.trial_catalog import TRIAL_CODE, ensure_trial
from app.modules.question_catalog_repair import sql_values, statement_sql
from app.runtime import Runtime


def apply(runtime, output_dir, admin_id=None):
    folder = Path(output_dir)
    folder.mkdir(parents=True, exist_ok=True)
    table = Base.metadata.tables["product_skus"]
    with runtime.db.session() as db:
        before = [dict(r) for r in db.execute(select(table).where(table.c.code == TRIAL_CODE)).mappings()]
        result = ensure_trial(runtime, db, admin_id)
        db.flush()
        after = dict(db.execute(select(table).where(table.c.id == result["id"])).mappings().one())
        statements = []
        old = next((r for r in before if r["id"] == result["id"]), None)
        if not old:
            statements.append(statement_sql(table.insert().prefix_with("IGNORE").values(**sql_values(after))))
        elif old != after:
            statements.append(statement_sql(table.update().where(table.c.id == after["id"]).values(**sql_values(after))))
        (folder / "before.json").write_text(json.dumps(before, ensure_ascii=False, indent=2, default=str) + "\n")
        (folder / "applied_local_mysql.sql").write_text("-- 本地已执行的单SKU变更快照，引用本地管理员ID；主网使用发布脚本或可移植增量SQL。\nSET NAMES utf8mb4;\nSTART TRANSACTION;\n" + "\n".join(statements) + "\nCOMMIT;\n")
    (folder / "result.json").write_text(json.dumps(result, ensure_ascii=False, indent=2, default=str) + "\n")
    return {"output_dir": str(folder), **result}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--apply", action="store_true")
    parser.add_argument("--admin-id")
    parser.add_argument("--output-dir", type=Path)
    args = parser.parse_args()
    if not args.apply:
        print(json.dumps(next(r for r in default_catalog() if r["code"] == TRIAL_CODE), ensure_ascii=False, indent=2))
        return
    runtime = Runtime()
    try:
        result = apply(runtime, args.output_dir or Path("var/run/starter-trial") / utcnow().strftime("%Y%m%dT%H%M%SZ"), args.admin_id)
        print(json.dumps({key: result[key] for key in ("id", "code", "status", "created", "amount_minor", "vip_days", "interview_credits", "new_user_only", "output_dir")}, ensure_ascii=False, indent=2))
    finally:
        runtime.db.engine.dispose()


if __name__ == "__main__":
    main()
