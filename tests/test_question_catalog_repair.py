import re

import pytest
from sqlalchemy import delete, select

from app.db import question_bank_repository as catalog
from app.db.models import Base
from app.modules.question_bank import QuestionBankService, question_candidates
from app.modules.question_catalog_repair import repair_pending_catalog
from app.modules.question_collection import QuestionCollectionService
from app.modules.question_positions import BACKEND_CODES, question_positions
from app.modules.question_quality import company_context, is_interview_prompt
from tests.test_question_bank import source_payload


@pytest.mark.parametrize("question", [
    "**后端**（例如微信、QQ、腾讯云）：图/DP/设计类，高频题包括LRU缓存，业务场景如消息队列的实现。",
    "**整体偏好**：算法面试以基础为核心，题量根据岗位设置。",
    "**Phase 1 (MVP)**：实现答题与评分 UI。", "1 道代码实现/SQL 思路题",
    "**监控 (单机和集群聚合)**：通过客户端可以实现秒级监控。",
    "发起方会申请事务id并保存到ThreadLocal中（为什么保存到ThreadLocal中？）",
])
def test_strict_collection_rejects_summaries_and_answer_prose(question):
    assert not is_interview_prompt(question)
    assert question_candidates("- "+question, {"strict_question_hints":True,"question_patterns":[r"^- (.+)$"]}) == []


@pytest.mark.parametrize("question", [
    "MySQL里面的快照读和当前读的区别（也忘记了。。。），有没有加锁", "可重复读怎么实现",
    "命令模式简单介绍", "介绍Git和SVN的区别", "实现二叉树的先序、中序、后序遍历",
])
def test_strict_collection_preserves_real_prompts_without_question_marks(question):
    assert is_interview_prompt(question)


def test_new_sources_infer_positions_without_broad_default_role_assignment():
    assert question_positions("什么是Nacos？", "Spring Cloud Alibaba.md", {}) == ["JAVA_BACKEND"]
    assert question_positions("Go效率为什么这么高？", "阿里面经.md", {}) == ["GO_BACKEND"]
    assert question_positions("MySQL如何实现事务隔离？", "阿里面经.md", {}) == BACKEND_CODES
    assert question_positions("幻读指的是啥，怎么引起的？", "阿里面经.md", {}) == BACKEND_CODES
    assert question_positions("可重复读怎么实现", "阿里面经.md", {}) == BACKEND_CODES
    assert question_positions("React如何管理状态？", "阿里面经.md", {}) == ["FRONTEND"]
    assert question_positions("职位要求尚待补充", "阿里面经.md", {}) == []
    assert question_positions("MySQL如何实现事务隔离？", "阿里面经.md", {"position_codes":["TEST_ENGINEER"]}) == ["TEST_ENGINEER"]


def test_product_names_do_not_become_employer_evidence():
    assert not re.search("Alibaba",company_context("Spring Cloud Alibaba.md"),re.I)
    assert "阿里面经" in company_context("阿里面经/Spring Cloud Alibaba.md")


def test_new_auto_imports_bind_roles_and_exclude_product_company_matches(client):
    rt=client.app.state.runtime
    with rt.db.session() as db:
        bank=QuestionBankService(db)
        source=bank.add_source(source_payload(include_json={"strict_question_hints":True,"require_company":True,
            "company_path_rules":[{"pattern":"阿里|Alibaba","companies":["阿里巴巴"]}]}))
        bank._github_license=lambda _:"MIT"
        bank._github_records=lambda _:(
            [{"path":path,"url":"https://github.com/example/"+path,"text":text} for path,text in [
                ("Spring Cloud Alibaba.md","### 什么是Nacos？"),
                ("阿里面经.md","### MySQL如何实现事务隔离？")]],{})
        result=bank.crawl_source(source,"MANUAL")
        assert result["created_count"]==1
        rows=bank.list_items()
        assert len(rows)==1 and rows[0]["position_codes_json"]==sorted(BACKEND_CODES)


def test_repair_only_unreviewed_imports_has_rollback_and_is_idempotent(client,tmp_path):
    rt=client.app.state.runtime
    with rt.db.session() as db:
        bank=QuestionBankService(db)
        source=bank.add_source(source_payload(include_json={"company_labels":["阿里巴巴"],
            "question_min_length":6, "question_patterns":[r"^### (.+)$"]}))
        bank._github_license=lambda _:"MIT"
        bank._github_records=lambda _:(
            [{"path":path,"url":"https://github.com/example/"+path,"text":text} for path,text in [
                ("Spring Cloud Alibaba.md","### 什么是Nacos？"),
                ("阿里面经.md","### MySQL如何实现事务隔离？\n### **整体偏好**：经典算法侧重代码实现。\n### Redis如何解决缓存穿透？")]],{})
        bank.crawl_source(source,"MANUAL")
        db.execute(delete(Base.metadata.tables["question_position_links"]))
        db.execute(bank.items.update().values(position_codes_json=[],job_families_json=[]))
        db.execute(bank.sources.update().where(bank.sources.c.id==source["id"]).values(include_json={
            "strict_question_hints":True,"require_company":True,
            "company_path_rules":[{"pattern":"阿里|Alibaba","companies":["阿里巴巴"]}]}))
        db.execute(bank.items.update().where(bank.items.c.question_text.like("Redis%")).values(review_status="APPROVED"))
    QuestionCollectionService(rt).configure(discover=False)
    result=repair_pending_catalog(rt,tmp_path)
    assert result["positioned"]==2 and result["restricted_non_questions"]==1
    assert result["unverified_company"]==1
    assert "INSERT IGNORE" in open(result["sql"]).read()
    assert "DELETE FROM question_position_links" in open(result["rollback_sql"]).read()
    if rt.db.engine.dialect.name == "mysql":
        def execute_backup(path):
            with rt.db.engine.connect() as connection:
                for statement in open(path).read().split(";"):
                    if statement.strip():
                        connection.exec_driver_sql(statement)
        execute_backup(result["sql"])
        execute_backup(result["rollback_sql"])
        with rt.db.session() as db:
            assert db.execute(select(Base.metadata.tables["question_position_links"])).first() is None
            assert all(row.status == "ACTIVE" for row in db.execute(select(bank.items.c.status)))
        execute_backup(result["sql"])
        execute_backup(result["sql"])
    with rt.db.session() as db:
        bank=QuestionBankService(db)
        rows=list(db.execute(select(bank.items)).mappings())
        approved=next(row for row in rows if row["review_status"]=="APPROVED")
        assert approved["position_codes_json"]==[] and approved["status"]=="ACTIVE"
        nacos=next(row for row in rows if "Nacos" in row["question_text"])
        assert nacos["position_codes_json"]==["JAVA_BACKEND"]
        assert catalog.catalog_links(db,nacos["id"],"question_company_links")[0]["association_type"]=="UNVERIFIED"
    again=repair_pending_catalog(rt,tmp_path)
    assert again["positioned"]==0 and again["restricted_non_questions"]==0
