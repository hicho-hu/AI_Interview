from sqlalchemy import create_engine, update
from sqlalchemy.orm import Session

from app.core.security import utcnow
from app.db import question_bank_repository as catalog
from app.db.models import Base
from app.db.question_catalog_data_v1 import company_rows, position_rows
from app.modules.question_bank import QuestionBankService, hash_text, question_candidates
from tests.conftest import interview, job, login


def setup_bank(tmp_path):
    engine = create_engine(f"sqlite:///{tmp_path}/question_bank.db")
    names = (
        "question_sources",
        "question_items",
        "question_crawl_runs",
        "interview_companies",
        "interview_positions",
        "question_company_links",
        "question_source_entries",
        "question_position_links",
    )
    Base.metadata.create_all(engine, tables=[Base.metadata.tables[name] for name in names])
    with engine.begin() as connection:
        connection.execute(Base.metadata.tables["interview_companies"].insert(), company_rows())
        connection.execute(Base.metadata.tables["interview_positions"].insert(), position_rows())
    return engine


def source_payload(**overrides):
    return {
        "name": "Example licensed source",
        "author_name": "Example Author",
        "source_type": "GITHUB",
        "source_url": "https://github.com/example/interview-questions",
        "branch": "main",
        "include_json": {"include": ["*.md"], "job_families": ["BACKEND"], "skills": ["redis"]},
        "permission_status": "OPEN_LICENSE",
        "license_type": "MIT",
        "commercial_allowed": True,
        "attribution_required": True,
        "enabled": True,
        **overrides,
    }


def test_question_cleanup_and_exact_dedup_hash():
    assert question_candidates("- Redis 缓存穿透与击穿有什么区别？") == ["Redis 缓存穿透与击穿有什么区别？"]
    assert hash_text("Redis 缓存？") == hash_text("Redis-缓存!")


def test_question_headings_exclude_answers_metadata_and_fenced_code():
    document = """---
description: How to answer questions from metadata?
---
### Q1: MySQL 如何实现事务隔离与并发控制？
答案：这就是为什么我们需要多版本并发控制。
```python
### Q999: This is a heading inside code that must be ignored?
print("如何从数据库读取这段代码？")
```
### Q2: 请解释 Transformer 的核心架构及实际应用
为什么缓存这些结果可以优化性能，这是答案的内容。
"""
    assert question_candidates(document) == [
        "MySQL 如何实现事务隔离与并发控制？",
        "请解释 Transformer 的核心架构及实际应用",
    ]


def test_question_lists_skip_frontmatter_and_unclosed_fences():
    document = """---
description: How to answer questions from metadata?
---
- Explain how transactions guarantee data consistency.
~~~sql
SELECT 'Why does this code contain a question?';
"""
    assert question_candidates(document) == ["Explain how transactions guarantee data consistency."]


def test_question_crawl_requires_verified_commercial_license_and_is_idempotent(tmp_path):
    engine = setup_bank(tmp_path)
    try:
        with Session(engine) as db:
            service = QuestionBankService(db)
            source = service.add_source(source_payload())
            service._github_license = lambda _: "MIT"
            service._github_records = lambda _: (
                [
                    {
                        "text": "## Redis\nRedis 缓存穿透和缓存击穿如何治理？",
                        "url": "https://github.com/example/questions.md",
                        "path": "questions.md",
                        "revision": "abc",
                    }
                ],
                {"tree_sha": "abc"},
            )
            first = service.crawl_source(source, "MANUAL")
            assert first["status"] == "SUCCEEDED"
            assert first["created_count"] == 1
            source_row = (
                db.execute(
                    Base.metadata.tables["question_sources"]
                    .select()
                    .where(Base.metadata.tables["question_sources"].c.id == source["id"])
                )
                .mappings()
                .one()
            )
            second = service.crawl_source(dict(source_row), "MANUAL")
            assert second["duplicate_count"] == 1
            items = service.list_items()
            assert len(items) == 1
            assert items[0]["review_status"] == "PENDING"
            assert (
                service.match(
                    "Python后端",
                    {"required_skills": ["Redis"]},
                    {"resume": {"skills": ["Redis"]}, "recent_employers": []},
                    "zh-CN",
                )
                == []
            )
            db.execute(update(Base.metadata.tables["question_items"]).values(review_status="APPROVED"))
            matches = service.match(
                "Python后端",
                {"required_skills": ["Redis"]},
                {"resume": {"skills": ["Redis"]}, "recent_employers": []},
                "zh-CN",
            )
            assert matches and matches[0]["attribution"] == "Example Author"
    finally:
        engine.dispose()


def test_unapproved_source_never_requests_or_ingests_content(tmp_path):
    engine = setup_bank(tmp_path)
    try:
        with Session(engine) as db:
            source = QuestionBankService(db).add_source(source_payload(permission_status="PENDING"))
            service = QuestionBankService(db)
            service._github_license = lambda _: (_ for _ in ()).throw(
                AssertionError("license check should not run")
            )
            result = service.crawl_source(source, "SCHEDULED")
            assert result["status"] == "FAILED"
            assert QuestionBankService(db).list_items() == []
    finally:
        engine.dispose()


def test_interview_plan_selects_an_approved_resume_matched_question(client):
    headers, _ = login(client)
    job_id = job(client, headers)
    runtime = client.app.state.runtime
    with runtime.db.session() as db:
        service = QuestionBankService(db)
        source = service.add_source(source_payload())
        now = utcnow()
        db.execute(
            Base.metadata.tables["question_items"]
            .insert()
            .values(
                id="question-bank-integration-1",
                question_text="在你负责的 Python 项目中，如何保障 FastAPI 服务的并发安全？",
                question_type="项目经验",
                job_families_json=["BACKEND"],
                skills_json=["Python", "FastAPI"],
                company_labels_json=[],
                position_codes_json=["PYTHON_BACKEND"],
                knowledge_points_json=["Python", "FastAPI", "并发"],
                experience_min_years=2,
                experience_max_years=10,
                assessment_objective="验证 Python 并发安全与项目实践经验",
                reference_answer=None,
                scoring_criteria_json=[],
                frequency_score=80,
                language="zh-CN",
                difficulty="MEDIUM",
                normalized_hash=hash_text("在你负责的 Python 项目中，如何保障 FastAPI 服务的并发安全？"),
                source_id=source["id"],
                source_url="https://github.com/example/questions.md",
                source_path="questions.md",
                source_revision="abc",
                attribution="Example Author",
                license_type="MIT",
                commercial_allowed=True,
                attribution_required=True,
                status="ACTIVE",
                review_status="APPROVED",
                created_at=now,
                updated_at=now,
            )
        )
        catalog.bind_positions(db, "question-bank-integration-1", ["PYTHON_BACKEND"])
    row = interview(client, headers, job_id)
    selected = row["plan"]["questions"][1]["text"]
    assert "保障 FastAPI 服务的并发安全" in selected
    assert "Example Author" in selected
    assert row["plan"]["bank_selections"]["1"]["item_id"] == "question-bank-integration-1"
