"""Repair only unreviewed, unclassified imports; preserve the approved catalog."""

import json
import re
from pathlib import Path

from sqlalchemy import String, literal, select
from sqlalchemy.dialects import mysql

from app.core.security import new_id, utcnow
from app.db import question_bank_repository as catalog
from app.db import question_collection_repository as collection
from app.db.models import Base
from app.modules.question_positions import question_positions
from app.modules.question_quality import company_context, is_interview_prompt


def statement_sql(statement):
    return str(statement.compile(dialect=mysql.dialect(), compile_kwargs={"literal_binds":True})) + ";"


def sql_values(values):
    return {key:literal(json.dumps(value, ensure_ascii=False), String()) if isinstance(value, (dict, list)) else value
            for key,value in values.items()}


def repair_pending_catalog(rt, output_dir=Path("var/run/question-bank")):
    stamp = utcnow().strftime("%Y%m%dT%H%M%SZ") + "-" + new_id()[:8]
    output_dir = Path(output_dir)
    output_dir.mkdir(parents=True, exist_ok=True)
    forward, rollback = [], []
    summary = {"scanned":0,"positioned":0,"restricted_non_questions":0,"unverified_company":0,"unclassified":0}
    items = Base.metadata.tables["question_items"]
    company_links = Base.metadata.tables["question_company_links"]
    position_links = Base.metadata.tables["question_position_links"]
    pending_ids = select(items.c.id).where(items.c.review_status == "PENDING")
    sources = {}
    with rt.db.session() as db:
        rows = catalog.pending_without_positions(db)
        snapshot = [{key:row[key] for key in ("id","status","job_families_json","position_codes_json")}
                    for row in rows]
        (output_dir / f"catalog-before-{stamp}.json").write_text(json.dumps(snapshot,ensure_ascii=False,indent=2))
        for row in rows:
            summary["scanned"] += 1
            if row["source_id"] not in sources:
                sources[row["source_id"]] = catalog.source_by_id(db, row["source_id"])
            source = sources[row["source_id"]]
            options = source["include_json"] or {}
            if options.get("strict_question_hints") and not is_interview_prompt(row["question_text"]):
                catalog.restrict_question(db, row["id"])
                summary["restricted_non_questions"] += 1
            else:
                codes = question_positions(row["question_text"], row["source_path"], options)
                if codes:
                    catalog.bind_positions(db, row["id"], codes)
                    summary["positioned"] += 1
                else:
                    summary["unclassified"] += 1
                cleaned = company_context(row["source_path"])
                rules = options.get("company_path_rules", [])
                if cleaned != row["source_path"] and not any(re.search(rule["pattern"],cleaned) for rule in rules):
                    old_links = catalog.catalog_links(db,row["id"],"question_company_links")
                    catalog.unverify_question_company(db,row["id"])
                    summary["unverified_company"] += 1
                    for link in old_links:
                        forward.append(statement_sql(company_links.update().where(company_links.c.id==link["id"],company_links.c.question_id.in_(pending_ids)).values(
                            association_type="UNVERIFIED",updated_at=utcnow())))
                        rollback.append(statement_sql(company_links.update().where(company_links.c.id==link["id"],company_links.c.question_id.in_(pending_ids)).values(
                            association_type=link["association_type"],updated_at=utcnow())))
                for link in catalog.catalog_links(db,row["id"],"question_position_links"):
                    values = select(*(literal(value,type_=position_links.c[key].type) for key,value in link.items())).where(
                        select(items.c.id).where(items.c.id==row["id"],items.c.review_status=="PENDING").exists())
                    forward.append(statement_sql(position_links.insert().prefix_with("IGNORE").from_select(list(link),values)))
                    rollback.append(statement_sql(position_links.delete().where(position_links.c.id==link["id"],position_links.c.question_id.in_(pending_ids))))
            # Snapshot only the public question's changed catalog attributes.
            refreshed = catalog.question_by_id(db,row["id"])
            changed = {key:refreshed[key] for key in ("status","job_families_json","position_codes_json")
                       if refreshed[key] != row[key]}
            if changed:
                forward.append(statement_sql(items.update().where(items.c.id==row["id"],items.c.review_status=="PENDING").values(
                    **sql_values(changed),updated_at=utcnow())))
                rollback.append(statement_sql(items.update().where(items.c.id==row["id"],items.c.review_status=="PENDING").values(
                    **sql_values({key:row[key] for key in changed}),updated_at=utcnow())))
        summary["current_count"] = collection.refresh_count(db)
        header = "-- 待审核新题岗位回填与误收修正；不修改已审核题目。无DDL。执行前保留备份。\nSET NAMES utf8mb4;\nSTART TRANSACTION;\n"
        forward_path = output_dir / f"catalog-repair-{stamp}.sql"
        rollback_path = output_dir / f"catalog-rollback-{stamp}.sql"
        forward_path.write_text(header + "\n".join(forward) + "\nCOMMIT;\n")
        rollback_path.write_text("-- 仅适用本轮修正后、人工进一步编辑前；按快照恢复，不回滚结构。\n" + header + "\n".join(reversed(rollback)) + "\nCOMMIT;\n")
    return {**summary,"sql":str(forward_path),"rollback_sql":str(rollback_path)}
