"""Preview or apply the versioned growth price book; export local DML/rollback receipts."""

import argparse
import json
from pathlib import Path

from sqlalchemy import select

from app.core.security import utcnow
from app.db.models import Base
from app.modules.billing.catalog import CATALOG_RELEASE, default_catalog
from app.modules.billing.catalog_rollout import rollout_catalog
from app.modules.question_catalog_repair import sql_values, statement_sql
from app.runtime import Runtime


def apply(runtime, output_dir, admin_id=None, publish_new_user_offers=True):
    folder = Path(output_dir)
    folder.mkdir(parents=True, exist_ok=True)
    products = Base.metadata.tables["product_skus"]
    invitations = Base.metadata.tables["invitation_configs"]
    with runtime.db.session() as db:
        before = [dict(row) for row in db.execute(select(products)).mappings()]
        before_invitations = [dict(row) for row in db.execute(select(invitations)).mappings()]
        result = rollout_catalog(runtime, db, admin_id, publish_new_user_offers)
        after = [dict(row) for row in db.execute(select(products)).mappings()]
        after_invitations = [dict(row) for row in db.execute(select(invitations)).mappings()]
        header = "-- 本地已执行的套餐配置快照；按本地商品及管理员ID匹配。主网请运行发布脚本，不直接重放此文件。\nSET NAMES utf8mb4;\nSTART TRANSACTION;\n"
        forward, rollback = [], []
        old = {row["id"]: row for row in before}
        new = {row["id"]: row for row in after}
        for row in after:
            if row["id"] not in old:
                forward.append(
                    statement_sql(products.insert().prefix_with("IGNORE").values(**sql_values(row)))
                )
                rollback.append(
                    statement_sql(
                        products.update()
                        .where(products.c.id == row["id"], products.c.status == "PUBLISHED")
                        .values(status="RETIRED", updated_at=utcnow())
                    )
                )
            elif row["status"] != old[row["id"]]["status"]:
                forward.append(
                    statement_sql(
                        products.update()
                        .where(products.c.id == row["id"], products.c.status == old[row["id"]]["status"])
                        .values(status=row["status"], updated_at=row["updated_at"])
                    )
                )
        # Retire newly published versions before restoring previously published rows.
        for row in before:
            if row["status"] == "PUBLISHED" and new[row["id"]]["status"] == "RETIRED":
                rollback.append(
                    statement_sql(
                        products.update()
                        .where(products.c.id == row["id"], products.c.status == "RETIRED")
                        .values(status="PUBLISHED", updated_at=utcnow())
                    )
                )
        previous_invitation_ids = {row["id"] for row in before_invitations}
        for row in after_invitations:
            if row["id"] not in previous_invitation_ids:
                forward.append(
                    statement_sql(invitations.insert().prefix_with("IGNORE").values(**sql_values(row)))
                )
        if result["invitation_changed"]:
            old_config = result["before_invitation"]
            from uuid import uuid4

            # A compensating version preserves registrations already attributed to the new rule.
            old_values = {
                key: old_config[key] for key in ("enabled", "threshold", "inviter_rewards", "invitee_rewards")
            }
            maximum = max((row["version"] for row in after_invitations), default=0)
            rollback.append(
                statement_sql(
                    invitations.insert().values(
                        id=str(uuid4()),
                        version=maximum + 1,
                        created_by=result["admin_id"],
                        created_at=utcnow(),
                        updated_at=utcnow(),
                        **sql_values(old_values),
                    )
                )
            )
        (folder / "before.json").write_text(
            json.dumps(
                {"products": before, "invitations": before_invitations},
                ensure_ascii=False,
                indent=2,
                default=str,
            )
        )
        (folder / "apply_local_mysql.sql").write_text(header + "\n".join(forward) + "\nCOMMIT;\n")
        (folder / "rollback_local_mysql.sql").write_text(
            "-- 仅在未继续发布其他版本前回退；保留所有订单及已购权益，不删除历史商品。\n"
            + header
            + "\n".join(rollback)
            + "\nCOMMIT;\n"
        )
    result["output_dir"] = str(folder)
    (folder / "result.json").write_text(json.dumps(result, ensure_ascii=False, indent=2, default=str))
    return result


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--apply", action="store_true")
    parser.add_argument("--admin-id")
    parser.add_argument(
        "--defer-new-user", action="store_true", help="主网未部署限购校验时，仅同步新手礼包草稿"
    )
    parser.add_argument("--output-dir", type=Path)
    args = parser.parse_args()
    if not args.apply:
        print(
            json.dumps(
                {"release": CATALOG_RELEASE, "products": default_catalog(), "applied": False},
                ensure_ascii=False,
                indent=2,
            )
        )
        return
    rt = Runtime()
    try:
        folder = args.output_dir or Path("var/run/package-redesign") / utcnow().strftime("%Y%m%dT%H%M%SZ")
        print(
            json.dumps(
                apply(rt, folder, args.admin_id, not args.defer_new_user),
                ensure_ascii=False,
                default=str,
                indent=2,
            )
        )
    finally:
        rt.db.engine.dispose()


if __name__ == "__main__":
    main()
