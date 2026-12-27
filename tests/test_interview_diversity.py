from collections import Counter

import pytest

from app.core.errors import BusinessError
from app.db.interview_repository import question_history
from app.modules.interview.diversity import balance_slot, experience_slot, repeated
from app.modules.interview.planner import planning_slots, validate_question
from tests.conftest import interview, login
from tests.test_interview_planner import JD, blueprint


@pytest.mark.parametrize("duration", [15, 30, 45])
@pytest.mark.parametrize("count", [2, 3, 5, 10, 20])
def test_experience_main_questions_never_exceed_half_even_when_extended(duration, count):
    bp = blueprint(duration_minutes=duration, question_count=count)
    for total in [count, bp["target_question_count"], bp["target_question_count"] + 8]:
        slots = planning_slots(bp, total)
        assert sum(experience_slot(slot) for slot in slots) <= total // 2
        assert {slot["company"] for slot in slots if slot["company"]} <= {"丙科技有限公司", "乙科技有限公司"}


def test_balance_replaces_an_experience_question_when_followups_used_its_budget():
    bp = blueprint()
    slot = next(s for s in planning_slots(bp, 10) if experience_slot(s))
    replacement = balance_slot(slot, bp, [{"category":"work_experience"}, {"category":"technical"}])
    assert not experience_slot(replacement)
    assert replacement["jd_evidence"] in JD
    assert balance_slot(slot, bp, [{"category":"technical"}]) == slot


def test_old_employer_is_rejected_even_if_a_model_mentions_a_recent_company_too():
    bp = blueprint()
    bp["excluded_employers"] = ["甲科技有限公司"]
    slot = next(s for s in planning_slots(bp, 10) if s["company"] == "丙科技有限公司")
    with pytest.raises(BusinessError, match="最近两家"):
        validate_question({"text":"在丙科技有限公司与甲科技有限公司，你如何选择技术方案？", "competency":"方案选择",
                           "question_type":"经历深挖", "jd_evidence":"负责 Python API 开发"}, slot, bp)


def test_duplicate_detection_catches_rephrases_and_ordinal_only_changes():
    assert repeated("请说明Redis缓存击穿的处理方法？", ["请说明 Redis 缓存击穿的处理方法。"])
    assert repeated("针对第2项岗位要求，请说明测试设计方法。", ["针对第1项岗位要求，请说明测试设计方法。"])
    assert not repeated("如何分析MySQL的执行计划并验证索引选择？", ["Redis如何处理缓存击穿？"])


def test_same_owner_same_role_gets_fresh_opening_and_other_owners_are_not_consulted(client):
    headers, uid = login(client)
    first = interview(client, headers, config={"question_count":5}, key="variation-one")
    second = interview(client, headers, first["job_profile_id"], config={"question_count":5}, key="variation-two")
    assert not repeated(second["current_question"]["question"], [first["current_question"]["question"]])
    other, other_uid = login(client, "diversity-other")
    outsider = interview(client, other, config={"question_count":5}, key="variation-other")
    rt = client.app.state.runtime
    with rt.db.session() as db:
        encrypted, count = question_history(db, uid, second["id"], first["job_title"])
        texts = [rt.security.decrypt(value) for value in encrypted]
        assert count == 1 and texts == [first["current_question"]["question"]]
        assert question_history(db, other_uid, outsider["id"], first["job_title"]) == ([], 0)
    assert second["plan"]["diversity_policy"]["history_question_count"] == 1
    assert Counter(q["category"] for q in second["plan"]["questions"])["work_experience"] <= 2
