"""Public company-source directory. Metadata sources never grant commercial copying rights."""

import re
from urllib.parse import quote

from sqlalchemy import select

from app.db import question_bank_repository as repo
from app.db.models import Base
from app.modules.question_bank import QuestionBankService
from app.modules.question_positions import BACKEND_CODES, question_positions
from app.schemas.admin import QuestionSourceCreate

COMPANY_FOLDERS = (
    ("阿里巴巴", "01.阿里篇"),
    ("华为", "02.华为篇"),
    ("百度", "03.百度篇"),
    ("腾讯", "04.腾讯篇"),
    ("美团", "05.美团篇"),
    ("字节跳动", "06.头条篇"),
    ("京东", "08.京东篇"),
)


def source_directory():
    configs = []
    definitions = [
        (
            "0voice/interview_internal_reference",
            "大厂经典面试资料·公司索引",
            "master",
            "UNKNOWN",
            [(name, folder) for name, folder in COMPANY_FOLDERS],
        ),
        (
            "0voice/Campus_recruitment_interview_questions",
            "校招面试资料·公司索引",
            "main",
            "CC-BY-NC-SA-4.0",
            [
                ("阿里巴巴", "阿里"),
                ("腾讯", "腾讯"),
                ("字节跳动", "字节面试题视频讲解"),
                ("百度", ""),
                ("京东", "京东"),
                ("华为", "华为面试题视频讲解"),
                ("美团", "美团面试题视频讲解"),
            ],
        ),
        (
            "wBingwei/companies-real-interview-questions",
            "国内公司面试资料·来源索引",
            "main",
            "UNKNOWN",
            [
                (name, alias)
                for name, alias in (
                    ("阿里巴巴", "阿里巴巴"),
                    ("腾讯", "腾讯"),
                    ("字节跳动", "字节跳动"),
                    ("百度", "百度"),
                    ("华为", "华为"),
                    ("美团", "美团"),
                )
            ],
        ),
    ]
    for repository, name, branch, license_type, folders in definitions:
        configs.append(
            QuestionSourceCreate(
                name=name,
                author_name=repository.split("/")[0],
                source_type="GITHUB",
                source_url=f"https://github.com/{repository}",
                branch=branch,
                permission_status="METADATA_ONLY",
                license_type=license_type,
                commercial_allowed=False,
                attribution_required=True,
                enabled=True,
                include_json={
                    "company_path_rules": [
                        {"pattern": "^" + re.escape(folder) + "(?:/|$)", "companies": [company]}
                        for company, folder in folders
                        if folder
                    ],
                    "catalog_entries": [
                        {
                            "path": folder or f"company:{company}",
                            "title": f"{company}·公开面试资料目录",
                            "url": f"https://github.com/{repository}/tree/{branch}/{quote(folder, safe='')}"
                            if folder
                            else f"https://github.com/{repository}",
                            "company_labels": [company],
                        }
                        for company, folder in folders
                    ],
                    "content_policy": "仅记录公开目录、文件标题、原始链接及公司归属；未经授权不保存题目正文",
                },
            ).model_dump()
        )
    configs.append(
        QuestionSourceCreate(
            name="牛客公开面经·公司来源索引",
            author_name="牛客原帖作者",
            source_type="WEB",
            source_url="https://www.nowcoder.com/discuss",
            permission_status="METADATA_ONLY",
            license_type="UNKNOWN",
            commercial_allowed=False,
            attribution_required=True,
            enabled=True,
            include_json={
                "catalog_entries": [
                    {
                        "path": "353158121138888704",
                        "title": "阿里腾讯后台Java社招面经",
                        "url": "https://www.nowcoder.com/discuss/353158121138888704",
                        "company_labels": ["阿里巴巴", "腾讯"],
                    },
                    {
                        "path": "353156168182865920",
                        "title": "字节、腾讯后台开发面经",
                        "url": "https://www.nowcoder.com/discuss/353156168182865920",
                        "company_labels": ["字节跳动", "腾讯"],
                    },
                    {
                        "path": "353154349205495808",
                        "title": "京东Java面经1+2+HR",
                        "url": "https://www.nowcoder.com/discuss/353154349205495808",
                        "company_labels": ["京东"],
                    },
                ]
            },
        ).model_dump()
    )
    return configs


def setup_catalog(db):
    service = QuestionBankService(db)
    registered = []
    for values in source_directory():
        old = (
            db.execute(select(service.sources).where(service.sources.c.source_url == values["source_url"]))
            .mappings()
            .first()
        )
        if old:
            registered.append({"id": old["id"], "name": old["name"]})
        else:
            created = service.add_source(values)
            registered.append({"id": created["id"], "name": created["name"]})
    # Replace broad source-wide labels with document-level position rules.
    for row in service.list_sources():
        options = dict(row["include_json"])
        if row["source_url"].endswith("xyma2003/interview-bagu"):
            options["position_rules"] = [
                {"pattern": "^frontend/", "positions": ["FRONTEND"]},
                {"pattern": "^backend/", "positions": BACKEND_CODES},
                {
                    "pattern": "^ai-agent/(?:ai_ml_basics|ai_training_multimodal)",
                    "positions": ["AI_ALGORITHM"],
                },
                {"pattern": "^ai-agent/", "positions": ["AI_APPLICATION", "AI_ALGORITHM"]},
            ]
        elif row["source_url"].endswith("yangshun/tech-interview-handbook"):
            options.update(question_kind="BEHAVIORAL", position_codes=["GENERAL"])
        elif row["source_url"].endswith("h5bp/Front-end-Developer-Interview-Questions"):
            options["position_codes"] = ["FRONTEND"]
        if options != row["include_json"]:
            service.update_source(row["id"], {"include_json": options})
    return registered


def backfill_positions(db, force=False):
    sources = Base.metadata.tables["question_sources"]
    items = Base.metadata.tables["question_items"]
    records = (
        db.execute(select(items, sources.c.include_json).join(sources, sources.c.id == items.c.source_id))
        .mappings()
        .all()
    )
    updated = 0
    links = Base.metadata.tables["question_position_links"]
    for row in records:
        if not force and db.execute(select(links.c.id).where(links.c.question_id == row["id"])).first():
            continue
        options = row["include_json"]
        codes = question_positions(row["question_text"], row["source_path"], options)
        repo.bind_positions(db, row["id"], codes, replace=True)
        if options.get("question_kind") == "BEHAVIORAL":
            db.execute(items.update().where(items.c.id == row["id"]).values(question_type="行为面试"))
        companies = (
            repo.resolve_companies(db, row["company_labels_json"]) if row["company_labels_json"] else []
        )
        if companies:
            repo.bind_question(db, row["id"], companies, row["source_url"], "UNVERIFIED")
        updated += 1
    return updated
