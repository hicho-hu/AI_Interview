from sqlalchemy import delete, func, select, update
from sqlalchemy.orm import Session

from app.db import question_bank_repository as repo
from app.db.models import Base
from app.modules.question_bank import QuestionBankService
from app.modules.question_positions import recruitment_positions
from tests.conftest import data, login
from tests.test_admin import admin_login
from tests.test_question_bank import setup_bank, source_payload


def ingest(service, source, text, path="questions.md", companies=None):
    service._github_license = lambda _: "MIT"
    service._github_records = lambda _: (
        [
            {
                "text": text,
                "path": path,
                "url": "https://github.com/example/" + path,
                "company_labels": companies or [],
                "revision": "abc",
            }
        ],
        {"files": {path: "abc"}},
    )
    return service.crawl_source(source, "MANUAL")


def test_duplicate_question_keeps_multiple_company_bindings_and_origins(tmp_path):
    engine = setup_bank(tmp_path)
    try:
        with Session(engine) as db:
            service = QuestionBankService(db)
            first = service.add_source(source_payload())
            second = service.add_source(source_payload(source_url="https://github.com/example/another"))
            text = "Redis 如何保证分布式锁释放操作的原子性？"
            assert ingest(service, first, text, companies=["阿里"])["created_count"] == 1
            assert ingest(service, second, text, companies=["头条"])["duplicate_count"] == 1
            item = service.list_items()[0]
            assert item["company_labels_json"] == ["字节跳动", "阿里巴巴"]
            assert db.scalar(select(func.count()).select_from(repo.tables()[1])) == 2
            assert db.scalar(select(func.count()).select_from(repo.tables()[2])) == 2
            assert repo.source_entries(db)["total"] == 2
    finally:
        engine.dispose()


def test_company_practice_source_keeps_association_unverified_even_with_company_heading(tmp_path):
    engine = setup_bank(tmp_path)
    try:
        with Session(engine) as db:
            service = QuestionBankService(db)
            source = service.add_source(
                source_payload(include_json={
                    "position_codes": ["AI_APPLICATION"],
                    "company_labels": ["美团"],
                    "company_association_type": "UNVERIFIED",
                })
            )
            assert ingest(service, source, "# 美团\n如何设计一个本地生活智能客服 Agent？")["created_count"] == 1
            association = service.list_items()[0]["company_associations"][0]
            assert association["association_type"] == "UNVERIFIED"
            assert all(company["question_count"] == 0 for company in repo.companies(db, public=True))
    finally:
        engine.dispose()


def test_metadata_source_records_companies_without_reading_or_exposing_bodies(tmp_path):
    engine = setup_bank(tmp_path)
    try:
        with Session(engine) as db:
            service = QuestionBankService(db)
            source = service.add_source(
                source_payload(
                    permission_status="METADATA_ONLY",
                    commercial_allowed=False,
                    include_json={
                        "catalog_entries": [
                            {
                                "path": "阿里目录",
                                "title": "公开资料索引",
                                "url": "https://github.com/example/repo",
                                "company_labels": ["阿里", "腾讯"],
                            }
                        ]
                    },
                )
            )
            service._github_records = lambda _: (_ for _ in ()).throw(AssertionError("must not fetch body"))
            result = service.crawl_source(source, "MANUAL")
            assert result["status"] == "SUCCEEDED"
            assert result["created_count"] == 0
            assert service.list_items() == []
            entries = repo.source_entries(db)
            assert entries["total"] == 2
            assert {row["company_name"] for row in entries["items"]} == {"阿里巴巴", "腾讯"}
            assert all(
                row["question_id"] is None and row["content_scope"] == "METADATA_ONLY"
                for row in entries["items"]
            )
            assert all(company["question_count"] == 0 for company in repo.companies(db, public=True))
    finally:
        engine.dispose()


def test_position_filter_precedes_resume_similarity_and_supports_general_questions(tmp_path):
    engine = setup_bank(tmp_path)
    try:
        with Session(engine) as db:
            # Exercise multilingual matching independently of the production
            # collector's new Chinese-only ingestion policy.
            service = QuestionBankService(db, chinese_only=False)
            backend = service.add_source(source_payload())
            frontend = service.add_source(
                source_payload(
                    source_url="https://github.com/example/frontend",
                    include_json={"position_codes": ["FRONTEND"]},
                )
            )
            general = service.add_source(
                source_payload(
                    source_url="https://github.com/example/behavioral",
                    include_json={"question_kind": "BEHAVIORAL"},
                )
            )
            python_text = "Python FastAPI 如何实现数据库访问的并发控制？"
            java_text = "Java Spring 如何实现 Redis 缓存的一致性控制？"
            frontend_text = "React 前端如何使用 Redis 查询接口处理页面状态？"
            ingest(service, backend, python_text + "\n" + java_text)
            ingest(service, frontend, frontend_text)
            ingest(service, general, "Tell me about a project that challenged you.")
            db.execute(update(repo.tables()[3]).values(review_status="APPROVED"))
            matches = service.match(
                "Python 后端工程师", {"required_skills": ["Redis", "React", "FastAPI"]}, {}, "zh-CN"
            )
            assert [item["question_text"] for item in matches] == [python_text]
            assert service.match("产品经理", {"required_skills": ["Redis", "React"]}, {}, "zh-CN") == []
            behavioral = service.match("产品经理", {"required_skills": ["project"]}, {}, "en-US")
            assert len(behavioral) == 1 and behavioral[0]["question_type"] == "行为面试"
            assert recruitment_positions("Java 测试负责人") == ["TEST_LEAD"]
            # Unassociated technical items cannot enter the interview through old JSON labels.
            db.execute(delete(Base.metadata.tables["question_position_links"]))
            assert (
                service.match("Python 后端工程师", {"required_skills": ["Python", "FastAPI"]}, {}, "zh-CN")
                == []
            )
    finally:
        engine.dispose()


def test_admin_company_and_position_bindings_and_public_visibility(client):
    headers, _ = admin_login(client)
    rt = client.app.state.runtime
    with rt.db.session() as db:
        service = QuestionBankService(db)
        source = service.add_source(source_payload())
        ingest(service, source, "Python FastAPI 如何实现数据库访问的并发控制？")
        item = service.list_items()[0]
        company = repo.get_company(db, "ALIBABA")
    company_id = company["id"]
    base = "/api/v1/admin/question-bank/items/" + item["id"]
    assert (
        client.put(
            base + "/companies",
            json={"company_ids": [company_id], "evidence_url": "https://example.com/report"},
        ).status_code
        == 401
    )
    data(
        client.put(
            base + "/companies",
            headers=headers,
            json={"company_ids": [company_id], "evidence_url": "https://example.com/report"},
        )
    )
    data(client.put(base + "/positions", headers=headers, json={"position_codes": ["PYTHON_BACKEND"]}))
    public_path = "/api/v1/question-bank/companies/" + company_id + "/questions"
    reader, _ = login(client, "catalog-reader")
    assert client.get(public_path).status_code == 401
    assert data(client.get(public_path + "?position_code=PYTHON_BACKEND", headers=reader))["total"] == 0
    data(client.patch(base + "/review?approved=true", headers=headers))
    assert data(client.get(public_path + "?position_code=PYTHON_BACKEND", headers=reader))["total"] == 1
    assert data(client.get(public_path + "?position_code=FRONTEND", headers=reader))["total"] == 0
    assert data(client.get("/api/v1/question-bank/companies"))[0]["code"] == "ALIBABA"
    assert len(data(client.get("/api/v1/admin/question-bank/positions", headers=headers))) >= 11


def test_company_evidence_requires_explicit_headings_or_labels():
    from app.db.question_catalog_data_v1 import company_rows
    from app.modules.question_bank import hash_text
    from app.modules.question_company_evidence import company_evidence

    document = """## ByteDance Software Engineer behavioral interview questions
- Tell me about a project that challenged you.
An answer may mention 腾讯 without establishing a company source.
## General interview practice
- What is the most important lesson from your project?
"""
    result = company_evidence(document, company_rows())
    assert result == {
        hash_text("Tell me about a project that challenged you."): {
            "companies": ["字节跳动"],
            "association_type": "PUBLIC_REPORT",
        }
    }
    mixed = """### Q1: Redis 如何保证缓存与数据库的一致性？
**高频公司**：阿里、腾讯
### Q2: Python asyncio 如何实现并发调用？
答案可以提到阿里或字节，但不表示这些公司考过。
"""
    result = company_evidence(mixed, company_rows())
    assert result == {
        hash_text("Redis 如何保证缓存与数据库的一致性？"): {
            "companies": ["阿里巴巴", "腾讯"],
            "association_type": "UNVERIFIED",
        }
    }


def test_existing_question_position_backfill_does_not_overwrite_manual_bindings(tmp_path):
    from app.modules.question_bank_catalog import backfill_positions, setup_catalog

    engine = setup_bank(tmp_path)
    try:
        with Session(engine) as db:
            service = QuestionBankService(db)
            source = service.add_source(
                source_payload(
                    source_url="https://github.com/xyma2003/interview-bagu",
                    include_json={
                        "position_codes": ["FRONTEND", "JAVA_BACKEND", "PYTHON_BACKEND", "AI_APPLICATION"]
                    },
                )
            )
            ingest(
                service, source, "Java Spring 如何实现 Redis 缓存的一致性控制？", path="backend/backend.md"
            )
            item = service.list_items()[0]
            db.execute(delete(Base.metadata.tables["question_position_links"]))
            setup_catalog(db)
            assert backfill_positions(db) == 1
            assert service.list_items()[0]["position_codes_json"] == ["JAVA_BACKEND"]
            repo.bind_positions(db, item["id"], ["FRONTEND"], replace=True)
            assert backfill_positions(db) == 0
            assert service.list_items()[0]["position_codes_json"] == ["FRONTEND"]
    finally:
        engine.dispose()


def test_positions_recognize_mixed_chinese_and_english_job_titles():
    from app.modules.question_positions import BACKEND_CODES, question_positions

    assert recruitment_positions("Go后端工程师") == ["GO_BACKEND"]
    assert recruitment_positions("AI应用工程师") == ["AI_APPLICATION"]
    assert recruitment_positions("SRE工程师") == ["SRE"]
    assert recruitment_positions("QA工程师") == ["TEST_ENGINEER"]
    assert question_positions(
        "JVM的垃圾回收机制是什么？", "backend/questions.md", {"position_codes": BACKEND_CODES}
    ) == ["JAVA_BACKEND"]
    assert question_positions(
        "GIL为什么影响并发执行？", "backend/questions.md", {"position_codes": BACKEND_CODES}
    ) == ["PYTHON_BACKEND"]
