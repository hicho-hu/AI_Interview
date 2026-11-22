"""Publish the current valid pending catalog with an idempotent data-change receipt."""

import json
from pathlib import Path

from sqlalchemy import literal, select

from app.core.security import new_id, utcnow
from app.db import question_bank_repository as catalog
from app.db import question_collection_repository as collection
from app.db.models import Base
from app.modules.admin.auth import AdminAuth
from app.modules.question_catalog_repair import sql_values, statement_sql
from app.modules.question_language import is_chinese_question
from app.modules.question_positions import question_positions, source_position_context
from app.modules.question_quality import is_publishable_prompt


def publish_pending_questions(runtime, output_dir=Path("var/run/question-bank")):
    stamp = utcnow().strftime("%Y%m%dT%H%M%SZ") + "-" + new_id()[:8]
    folder = Path(output_dir) / ("publication-" + stamp)
    folder.mkdir(parents=True, exist_ok=True)
    summary = {
        "approved": 0,
        "filtered_invalid": 0,
        "positions_added": 0,
        "without_position": 0,
        "historical_restricted": 0,
    }
    before, forward, rollback = [], [], []
    items = Base.metadata.tables["question_items"]
    position_links = Base.metadata.tables["question_position_links"]
    with runtime.db.session() as db:
        rows = catalog.pending_publication(db)
        sources = {}
        audit = AdminAuth(runtime, db)
        for row in rows:
            old = {
                key: row[key]
                for key in (
                    "id",
                    "normalized_hash",
                    "status",
                    "review_status",
                    "position_codes_json",
                    "job_families_json",
                )
            }
            old_links = {r["id"] for r in catalog.catalog_links(db, row["id"], "question_position_links")}
            before.append(old)
            if row["source_id"] not in sources:
                sources[row["source_id"]] = catalog.source_by_id(db, row["source_id"])
            source = sources[row["source_id"]]
            if (
                row["status"] == "RESTRICTED"
                or not is_chinese_question(row["question_text"])
                or not is_publishable_prompt(
                    row["question_text"],
                    row["source_path"],
                    (source["include_json"] or {}).get("require_company", False),
                )
            ):
                catalog.reject_invalid_pending(db, row["id"], expected_status=row["status"])
                summary["filtered_invalid"] += 1
                summary["historical_restricted"] += row["status"] == "RESTRICTED"
                audit.audit(
                    None,
                    "QUESTION_PUBLICATION_FILTERED",
                    row["id"],
                    "批量审核：非中文、非独立题目或不完整摘要，保留记录并下线",
                )
            else:
                if not old_links:
                    codes = question_positions(
                        row["question_text"],
                        source_position_context(source, row["source_path"]),
                        source["include_json"] or {},
                    )
                    catalog.bind_positions(db, row["id"], codes)
                    if codes:
                        summary["positions_added"] += 1
                if catalog.approve_pending_question(db, row["id"]):
                    summary["approved"] += 1
                    audit.audit(
                        None, "QUESTION_REVIEW", row["id"], "按用户指令批量审核有效题目，通过后自动同步主网"
                    )
            after = catalog.question_by_id(db, row["id"])
            if after["review_status"] == "APPROVED" and not after["position_codes_json"]:
                summary["without_position"] += 1
            changed = {
                key: after[key]
                for key in ("status", "review_status", "position_codes_json", "job_families_json")
            }
            for link in catalog.catalog_links(db, row["id"], "question_position_links"):
                if link["id"] not in old_links:
                    # Snapshot of this local operation; cloud updates go through the sync receiver.
                    values = select(
                        *(literal(value, type_=position_links.c[key].type) for key, value in link.items())
                    ).where(
                        select(items.c.id)
                        .where(items.c.id == row["id"], items.c.review_status == "PENDING")
                        .exists()
                    )
                    forward.append(
                        statement_sql(
                            position_links.insert().prefix_with("IGNORE").from_select(list(link), values)
                        )
                    )
                    rollback.append(
                        statement_sql(position_links.delete().where(position_links.c.id == link["id"]))
                    )
            forward.append(
                statement_sql(
                    items.update()
                    .where(
                        items.c.id == row["id"],
                        items.c.status == old["status"],
                        items.c.review_status == old["review_status"],
                    )
                    .values(**sql_values(changed), updated_at=after["updated_at"])
                )
            )
            rollback.append(
                statement_sql(
                    items.update()
                    .where(
                        items.c.id == row["id"],
                        items.c.status == after["status"],
                        items.c.review_status == after["review_status"],
                    )
                    .values(**sql_values({key: old[key] for key in changed}), updated_at=utcnow())
                )
            )
        summary["effective_big_tech_count"] = collection.refresh_count(db)
        summary["processed"] = len(rows)
        header = "-- 本地存量待审题审核、岗位补齐及无效内容下线快照，无DDL。主网通过同步接收更新，请勿重复直接执行到主网。\nSET NAMES utf8mb4;\nSTART TRANSACTION;\n"
        (folder / "before.json").write_text(json.dumps(before, ensure_ascii=False, indent=2))
        (folder / "publish.sql").write_text(header + "\n".join(forward) + "\nCOMMIT;\n")
        (folder / "rollback.sql").write_text(
            "-- 进一步人工编辑前使用，仅撤销本轮变更。\n"
            + header
            + "\n".join(reversed(rollback))
            + "\nCOMMIT;\n"
        )
    summary.update(
        snapshot=str(folder), sql=str(folder / "publish.sql"), rollback_sql=str(folder / "rollback.sql")
    )
    (folder / "result.json").write_text(json.dumps(summary, ensure_ascii=False, indent=2))
    return summary
