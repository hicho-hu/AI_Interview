from pathlib import Path

import pytest
from sqlalchemy import delete, select

from app.db import question_bank_repository as catalog
from app.db.models import Base
from app.modules.question_bank import QuestionBankService
from app.modules.question_positions import question_positions, source_position_context
from app.modules.question_publication import publish_pending_questions
from app.modules.question_quality import is_interview_prompt
from tests.test_question_bank import source_payload


def ingest(db, text, auto_publish=False, options=None):
    bank = QuestionBankService(db, auto_publish=auto_publish)
    source = bank.add_source(
        source_payload(
            source_url="https://github.com/example/front-end-interview",
            include_json={"question_min_length": 6, **(options or {})},
        )
    )
    bank._github_license = lambda _: "MIT"
    bank._github_records = lambda _: (
        [
            {
                "text": text,
                "path": "阿里面经.md",
                "url": "https://github.com/example/front-end-interview/blob/main/阿里面经.md",
            }
        ],
        {},
    )
    return bank, source, bank.crawl_source(source, "MANUAL")


def test_collected_valid_chinese_prompts_are_published_after_associations(client):
    with client.app.state.runtime.db.session() as db:
        bank, _, result = ingest(
            db,
            "### CORS原理是什么？\n### Redis如何避免缓存穿透？\n### How does caching work?",
            auto_publish=True,
            options={"company_labels": ["阿里巴巴"]},
        )
        assert result["created_count"] == result["automatic_published_count"] == 2
        assert result["filtered_english_count"] == 1
        rows = bank.list_items()
        assert all(
            row["review_status"] == "APPROVED" and row["position_codes_json"] == ["FRONTEND"] for row in rows
        )
        assert catalog.companies(db, public=True, position_code="FRONTEND")[0]["question_count"] == 2


def test_auto_publish_duplicate_is_idempotent_and_does_not_reactivate_rejections(client):
    with client.app.state.runtime.db.session() as db:
        bank, source, _ = ingest(db, "### Redis如何避免缓存穿透？")
        bank.auto_publish = True
        assert bank.crawl_source(source, "SCHEDULED")["automatic_published_count"] == 1
        assert bank.crawl_source(source, "SCHEDULED")["automatic_published_count"] == 0
        row = bank.list_items()[0]
        db.execute(
            bank.items.update()
            .where(bank.items.c.id == row["id"])
            .values(status="RESTRICTED", review_status="REJECTED")
        )
        assert bank.crawl_source(source, "SCHEDULED")["automatic_published_count"] == 0
        assert catalog.question_by_id(db, row["id"])["review_status"] == "REJECTED"


def test_auto_publish_discards_editorial_summaries_and_keeps_permission_gate(client):
    text = "### CORS原理是什么？\n### 二面6问：数据集如何构建；PPO的区别\n### 全文2527字备忘录体，什么是\n### 计算机本科科研经验贴（273赞，5图）"
    with client.app.state.runtime.db.session() as db:
        bank, source, result = ingest(
            db, text, auto_publish=True, options={"question_patterns": [r"^### (.+)$"]}
        )
        assert result["created_count"] == 1 and result["filtered_invalid_count"] == 3
        bank.update_source(source["id"], {"permission_status": "PENDING"})
        current = catalog.source_by_id(db, source["id"])
        assert bank.crawl_source(current, "MANUAL")["status"] == "FAILED"
        assert len(bank.list_items()) == 1


@pytest.mark.parametrize(
    "repo,path,prompt,expected",
    [
        ("front-end-interview", "阿里面经.md", "线程和进程有什么区别？", ["FRONTEND"]),
        ("Java-Interview", "字节面经.md", "CountDownLatch如何实现同步？", ["JAVA_BACKEND"]),
        ("sv_uvm_axi_notes", "字节-数字IC验证.md", "动态数组和队列的区别？", ["TEST_ENGINEER"]),
        ("questions", "腾讯.md", "CORS和CSRF有什么区别？", ["FRONTEND"]),
    ],
)
def test_role_context_uses_repository_evidence(repo, path, prompt, expected):
    assert question_positions(prompt, source_position_context({"repo": repo}, path), {}) == expected


def test_pending_publication_repairs_roles_filters_prose_and_can_replay_sql(client, tmp_path):
    rt = client.app.state.runtime
    with rt.db.session() as db:
        bank, _, _ = ingest(
            db,
            "### CORS原理是什么？\n### 整体偏好：如何理解这个岗位",
            options={"question_patterns": [r"^### (.+)$"], "company_labels": ["阿里巴巴"]},
        )
        links = Base.metadata.tables["question_position_links"]
        db.execute(delete(links))
        db.execute(bank.items.update().values(position_codes_json=[], job_families_json=[]))
    result = publish_pending_questions(rt, tmp_path)
    assert result["approved"] == result["filtered_invalid"] == result["positions_added"] == 1
    assert publish_pending_questions(rt, tmp_path)["processed"] == 0
    with rt.db.session() as db:
        rows = list(db.execute(select(bank.items)).mappings())
        assert next(row for row in rows if row["review_status"] == "APPROVED")["position_codes_json"] == [
            "FRONTEND"
        ]
        assert next(row for row in rows if row["review_status"] == "REJECTED")["status"] == "RESTRICTED"
    if rt.db.engine.dialect.name == "mysql":

        def execute(path):
            with rt.db.engine.connect() as connection:
                for statement in Path(path).read_text().split(";"):
                    if statement.strip():
                        connection.exec_driver_sql(statement)

        execute(result["rollback_sql"])
        with rt.db.session() as db:
            assert all(row["review_status"] == "PENDING" for row in db.execute(select(bank.items)).mappings())
            assert db.execute(select(links)).first() is None
        execute(result["sql"])
        execute(result["sql"])
        with rt.db.session() as db:
            assert (
                sum(row["review_status"] == "APPROVED" for row in db.execute(select(bank.items)).mappings())
                == 1
            )


def test_unknown_roles_do_not_get_fabricated_positions(client, tmp_path):
    rt = client.app.state.runtime
    with rt.db.session() as db:
        bank, source, _ = ingest(db, "### 如何设计一个尚未归类的专有领域实验？")
        db.execute(bank.sources.update().where(bank.sources.c.id == source["id"]).values(repo="domain-notes"))
        db.execute(delete(Base.metadata.tables["question_position_links"]))
        db.execute(bank.items.update().values(position_codes_json=[], job_families_json=[]))
    result = publish_pending_questions(rt, tmp_path)
    assert result["approved"] == 1 and result["without_position"] == 1


@pytest.mark.parametrize(
    "prompt",
    [
        "二面6问：数据集如何构建；PPO区别",
        "全文2527字备忘录体，什么是",
        "TikTok一面直录：岗位介绍",
        "三轮 HR 面或交叉面：为什么选择字节跳动",
        "只复述旧案例，没有说明如何调整。",
        "计算机相关专业，熟悉至少一门编程语言；",
        "模型输出如何排查——考问题定位能力",
        "上下文超限怎么处理（保留系统约束、当前问题",
        "项目深挖六问：为什么这样设计，怎么衡量效果",
    ],
)
def test_editorial_prompts_cannot_be_automatically_published(prompt):
    assert not is_interview_prompt(prompt)


def test_single_question_can_keep_round_label_but_tutorial_is_not_company_evidence():
    from app.modules.question_quality import is_publishable_prompt

    assert is_publishable_prompt("二面：Redis缓存穿透如何解决？", "面经/阿里.md", True)
    assert not is_publishable_prompt("如何部署到腾讯云静态托管？", "docs/tools/tencent-cloud.md", True)


def test_bulk_review_closes_old_restricted_drafts_without_republishing_them(client, tmp_path):
    rt = client.app.state.runtime
    with rt.db.session() as db:
        bank, _, _ = ingest(db, "### Redis如何解决缓存穿透？")
        row = bank.list_items()[0]
        db.execute(bank.items.update().where(bank.items.c.id == row["id"]).values(status="RESTRICTED"))
    result = publish_pending_questions(rt, tmp_path)
    assert result["approved"] == 0 and result["historical_restricted"] == result["filtered_invalid"] == 1
    with rt.db.session() as db:
        current = catalog.question_by_id(db, row["id"])
        assert current["status"] == "RESTRICTED" and current["review_status"] == "REJECTED"
