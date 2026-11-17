"""Resolve stored questions against explicit company annotations in their licensed source files."""

import json
from pathlib import Path
from urllib.parse import quote

import httpx
from sqlalchemy import func, select

from app.core.config import Settings
from app.db import question_bank_repository as repo
from app.db.models import Base
from app.db.repository import Database
from app.modules.question_bank import hash_text
from app.modules.question_company_evidence import company_evidence


def main():
    database = Database(Settings())
    try:
        with database.session() as db:
            table = Base.metadata.tables["question_items"]
            sources = Base.metadata.tables["question_sources"]
            records = (
                db.execute(
                    select(
                        table,
                        sources.c.owner,
                        sources.c.repo,
                        sources.c.branch,
                        sources.c.permission_status.label("source_permission"),
                        sources.c.commercial_allowed.label("source_commercial"),
                    ).join(sources, sources.c.id == table.c.source_id)
                )
                .mappings()
                .all()
            )
            company_rows = repo.companies(db)
        grouped = {}
        for row in records:
            if row["source_permission"] in ("AUTHORIZED", "OPEN_LICENSE") and row["source_commercial"]:
                grouped.setdefault(
                    (row["owner"], row["repo"], row["branch"] or "main", row["source_path"]), []
                ).append(row)
        matched = set()
        with httpx.Client(timeout=25, headers={"User-Agent": "AI-Interview-QuestionBank/1.0"}) as client:
            for (owner, repository, branch, path), rows in grouped.items():
                public_url = f"https://github.com/{owner}/{repository}/blob/{quote(branch, safe='')}/{quote(path, safe='/')}"
                response = client.get(
                    f"https://raw.githubusercontent.com/{owner}/{repository}/{quote(branch, safe='')}/{quote(path, safe='/')}"
                )
                response.raise_for_status()
                evidence = company_evidence(response.text, company_rows)
                with database.session() as db:
                    for row in rows:
                        if row["source_url"].startswith("https://api.github.com/"):
                            db.execute(
                                table.update().where(table.c.id == row["id"]).values(source_url=public_url)
                            )
                        declaration = evidence.get(hash_text(row["question_text"]))
                        if declaration:
                            companies = repo.resolve_companies(db, declaration["companies"])
                            repo.bind_question(
                                db, row["id"], companies, public_url, declaration["association_type"]
                            )
                            for company in companies:
                                repo.store_source_entry(
                                    db,
                                    {
                                        "id": row["source_id"],
                                        "license_type": row["license_type"],
                                        "author_name": row["attribution"],
                                    },
                                    {
                                        "path": path,
                                        "title": row["question_text"],
                                        "url": public_url,
                                        "revision": row["source_revision"],
                                    },
                                    company,
                                    row["id"],
                                )
                            matched.add(row["id"])
                print(
                    json.dumps(
                        {
                            "document": path,
                            "questions": len(rows),
                            "explicit_company_questions": sum(
                                hash_text(row["question_text"]) in evidence for row in rows
                            ),
                        },
                        ensure_ascii=False,
                    ),
                    flush=True,
                )
        with database.session() as db:
            links = Base.metadata.tables["question_company_links"]
            linked = db.scalar(select(func.count(func.distinct(links.c.question_id))))
            company_links = db.scalar(select(func.count()).select_from(links))
        result = {
            "examined_questions": len(records),
            "matched_in_this_run": len(matched),
            "company_associated_questions": linked,
            "question_company_links": company_links,
            "general_questions": len(records) - linked,
        }
        path = Path("var/run/question-bank/company-backfill.json")
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(json.dumps(result, ensure_ascii=False, indent=2))
        print(json.dumps(result, ensure_ascii=False), flush=True)
    finally:
        database.engine.dispose()


if __name__ == "__main__":
    main()
