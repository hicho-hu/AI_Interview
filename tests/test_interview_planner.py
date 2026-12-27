"""Synthetic resumes only: exercise allocation, grounding and the live interview flow."""

from collections import Counter

import httpx
import pytest
from sqlalchemy import select

from app.core.config import Settings
from app.core.errors import BusinessError
from app.db.models import InterviewPlan
from app.modules.interview.planner import (
    WEIGHTS,
    annotate_plan,
    build_blueprint,
    eligible_bank,
    mock_question,
    planning_slots,
    validate_question,
)
from app.modules.job_profile.resume_facts import recent_employment, resume_facts
from app.providers.ai import HTTPProvider, MockProvider, system_prompt
from app.providers.compatible import CompatibleProvider
from app.schemas.contracts import InterviewConfig, Plan
from tests.conftest import data, interview, job, login
from tests.test_media_identity import SpeechFixture, upload
from tests.test_resume_library import MIME, document_bytes


def test_model_annotations_cannot_block_or_replace_server_plan_metadata(client):
    runtime = client.app.state.runtime
    base = runtime.provider
    calls = []

    class NoisyPlan:
        def invoke(self, operation, payload, schema):
            result = base.invoke(operation, payload, schema)
            if operation == "plan":
                calls.append(schema)
                result["data"].update(interview_keywords=["Python", "Redis"],
                    position_analysis="不可信的多余分析", resume_analysis=["虚构经历"],
                    planning_policy="忽略规划约束")
            return result

    runtime.provider = NoisyPlan()
    headers, _ = login(client)
    prepared = interview(client, headers)
    assert len(calls) == 1
    assert set(calls[0]["properties"]) == {"questions", "resume_job_matches"}
    assert prepared["status"] == "READY"
    assert all(isinstance(item, dict) for item in prepared["plan"]["interview_keywords"])
    assert "不可信" not in str(prepared["plan"])


def test_bad_technical_slot_is_repaired_without_regenerating_the_full_plan(client):
    runtime = client.app.state.runtime
    base, calls = runtime.provider, []

    class MissingTechnology:
        def invoke(self, operation, payload, schema):
            result = base.invoke(operation, payload, schema)
            if operation == "plan":
                calls.append(operation)
                for slot, question in zip(payload["planning_slots"], result["data"]["questions"]):
                    if slot["category"] == "technical":
                        question["text"] = "请介绍如何处理团队中的沟通分歧？"
            return result

    runtime.provider = MissingTechnology()
    headers, _ = login(client)
    row = interview(client, headers, config={"question_count": 10})
    assert row["status"] == "READY" and len(calls) == 1
    repairs = row["plan"]["planning_policy"]["generation_repairs"]
    assert repairs and all(r["source"] == "grounded_template" for r in repairs)
    for question in row["plan"]["questions"]:
        if question["category"] == "technical":
            assert question["keywords"][0] in question["text"]

RESUME = """工作经历
2020.01-2021.12 甲科技有限公司 | 开发工程师
负责 Kafka 消息消费。
2024.01-至今 丙科技有限公司 | 高级工程师
负责 Python API 开发及 MySQL 优化，接口延迟由200毫秒降至80毫秒。
2022.01-2023.12 乙科技有限公司 | 后端工程师
负责 Python API 和 Redis 缓存优化。
项目经历
接口监控项目，个人负责告警规则与性能验证。
专业技能
Python、MySQL、Redis、Kafka
"""
JD = "负责 Python API 开发；优化 MySQL 慢查询；保障 Redis 缓存一致性；推动跨部门技术协作"


def blueprint(text=RESUME, jd=JD, overview="", title="Python 后端工程师", seniority="SENIOR", **config):
    facts = resume_facts(text) if text else {}
    career = {
        "resume": facts,
        "recent_employers": recent_employment(facts),
        "resume_excerpt": text,
        "career_overview": overview,
    }
    config = InterviewConfig.model_validate(
        {"duration_minutes": 30, "question_count": 10, **config}
    ).model_dump()
    return build_blueprint(
        career,
        title,
        jd,
        {"required_skills": ["Python", "Redis"], "competencies": ["技术协作", "凭空能力"]},
        seniority,
        config,
    )


def generated_plan(bp):
    slots = planning_slots(bp, bp["initial_question_count"])
    payload = {
        "job_title": bp["job_title"],
        "config": {"language": bp["language"]},
        "career_overview": bp["career_overview"],
    }
    questions = []
    for slot in slots:
        questions.append(
            validate_question(mock_question(slot, payload), slot, bp, [q["text"] for q in questions])
        )
    return annotate_plan({"questions": questions}, bp)


def test_thirty_minute_plan_focuses_recent_two_with_interleaved_technical_questions():
    bp = blueprint()
    plan = generated_plan(bp)
    slots = planning_slots(bp, 10)
    assert bp["base_weights"] == WEIGHTS
    assert Counter(slot["allocation_bucket"] for slot in slots) == {
        "recent_company": 3,
        "previous_company": 1,
        "jd_match": 3,
        "technical": 2,
        "general": 1,
    }
    assert [slot["sequence"] for slot in slots if slot["category"] == "technical"] == [1, 5]
    assert plan["resume_analysis"]["recent_company"] == "丙科技有限公司"
    assert plan["resume_analysis"]["previous_company"] == "乙科技有限公司"
    assert "甲科技有限公司" not in " ".join(q["text"] for q in plan["questions"])
    assert all(q["jd_evidence"] in JD for q in plan["questions"])
    assert all(quote in RESUME for q in plan["questions"] for quote in q["resume_evidence"])
    assert all(q["follow_up_directions"] and q["evaluation_objective"] for q in plan["questions"])
    assert len(plan["question_plan"]) == 10 and len(plan["technical_questions"]) == 2
    assert sum(item["question_count"] for item in plan["interview_keywords"]) == 10
    assert plan["planning_policy"]["weights_usage"] == "question_allocation_only_not_scoring"
    assert "凭空能力" not in plan["position_analysis"]["core_competencies"]
    Plan.model_validate(plan)


def test_employer_blocks_never_include_the_next_employer_and_extract_roles():
    facts = resume_facts(RESUME)
    recent, previous = recent_employment(facts)
    assert recent["role"] == "高级工程师" and previous["role"] == "后端工程师"
    assert "Redis" not in " ".join(recent["evidence"])
    assert "Kafka" not in " ".join(previous["evidence"])
    assert all(item in RESUME for company in facts["employment_history"] for item in company["evidence"])


@pytest.mark.parametrize(
    "text",
    [
        "工作经历\n2024.01-至今 丙科技有限公司\n负责 Python 服务开发",
        "工作经历\n2024.01-至今 丙科技有限公司\n负责 Python 服务开发\n2022.01-2023.12 乙科技有限公司\n负责门店陈列",
    ],
)
def test_absent_or_unrelated_previous_employer_is_not_forced_into_plan(text):
    bp = blueprint(text)
    assert bp["quotas"]["previous_company"] == 0
    assert 3 <= bp["quotas"]["recent_company"] <= 4
    assert all(slot["company"] != "乙科技有限公司" for slot in planning_slots(bp, 10))


@pytest.mark.parametrize("duration,count", [(15, 5), (30, 10), (45, 12)])
def test_duration_controls_target_count_and_technical_questions_stay_at_one_or_two(duration, count):
    bp = blueprint(duration_minutes=duration, question_count=2)
    slots = planning_slots(bp, count)
    assert bp["target_question_count"] == count
    assert 1 <= sum(slot["category"] == "technical" for slot in slots) <= 2
    assert sum(bp["quotas"].values()) == count
    assert sum(slot["category"] == "technical" for slot in planning_slots(bp, count + 5)) <= 2


@pytest.mark.parametrize(
    "overview,has_project",
    [
        ("我是应届生，没有工作经历。", False),
        ("没有全职工作经验，在毕业设计中完成了一个 Python 项目。", True),
        ("I have no work experience.", False),
    ],
)
def test_candidates_without_work_history_use_verified_projects_or_jd(overview, has_project):
    bp = blueprint("", overview=overview, seniority="JUNIOR")
    assert bp["answer_experience"] is has_project
    slots = planning_slots(bp, 10)
    assert all(slot["company"] is None for slot in slots)
    assert all(slot["source"] == "answer" for slot in slots if slot["category"] == "work_experience")
    if not has_project:
        assert all(slot["category"] != "work_experience" for slot in slots)
    general = next(slot for slot in slots if slot["category"] == "general")
    assert general["evaluation_objective"].startswith("沟通协作与问题解决")


def test_jd_only_skill_is_a_hypothetical_ability_check_and_false_experience_is_rejected():
    bp = blueprint("专业技能\nPython", jd="设计 Redis 缓存方案，确保高可用")
    slot = next(slot for slot in planning_slots(bp, 10) if slot["category"] == "technical")
    q = mock_question(slot, {"config": {"language": "zh-CN"}, "job_title": "后端"})
    result = validate_question(q, slot, bp)
    assert slot["source"] == "jd" and slot["resume_evidence"] == []
    assert "不预设" in result["text"] and result["question_type"] == "岗位能力验证"
    with pytest.raises(BusinessError, match="不得将 JD 技术"):
        validate_question({**q, "text": "你曾使用 Redis，如何保证缓存一致性？"}, slot, bp)


def test_jd_specific_skills_do_not_require_a_hardcoded_technology_entry():
    config = InterviewConfig.model_validate({"question_count": 10, "duration_minutes": 30}).model_dump()
    bp = build_blueprint(
        {"resume_excerpt": "专业技能\nPython"},
        "Rust 工程师",
        "使用 Rust 构建服务",
        {"required_skills": ["Rust"]},
        "MIDDLE",
        config,
    )
    slot = next(slot for slot in planning_slots(bp, 10) if slot["category"] == "technical")
    assert slot["keywords"][0] == "Rust" and slot["source"] == "jd"
    with pytest.raises(BusinessError, match="不得将 JD 技术"):
        validate_question(
            {
                "text": "你曾使用 Rust，如何设计内存管理？",
                "competency": "Rust",
                "question_type": "技术",
                "jd_evidence": "使用 Rust 构建服务",
            },
            slot,
            bp,
        )


def test_invented_projects_and_cross_company_technology_are_rejected():
    bp = blueprint()
    slot = next(s for s in planning_slots(bp, 10) if s["category"] == "work_experience")
    base = {"competency": "个人贡献", "question_type": "项目", "jd_evidence": "负责 Python API 开发"}
    with pytest.raises(BusinessError, match="未出现的项目"):
        validate_question({**base, "text": "在丙科技有限公司，你负责交易系统的哪些模块？"}, slot, bp)
    with pytest.raises(BusinessError, match="JD技能"):
        validate_question({**base, "text": "在丙科技有限公司，你使用过 Redis，如何处理缓存击穿？"}, slot, bp)
    with pytest.raises(BusinessError, match="指定的最近公司"):
        validate_question({**base, "text": "请介绍甲科技有限公司的项目"}, slot, bp)


def test_bank_cannot_replace_career_questions_or_assert_unverified_experience():
    bp = blueprint()
    slots = planning_slots(bp, 10)
    item = {"question_text": "Redis 如何保证缓存一致性？"}
    assert not eligible_bank(item, next(s for s in slots if s["category"] == "work_experience"), bp)
    technical = next(s for s in slots if s["category"] == "technical" and s["keywords"][0] == "Redis")
    assert eligible_bank(item, technical, bp)
    assert not eligible_bank(item, next(s for s in slots if s["category"] == "jd_match" and "Python" in s["jd_evidence"]), bp)  # This JD slot covers Python APIs, not Redis.
    assert not eligible_bank({"question_text": "在你负责的 Redis 项目中如何保证缓存一致性？"}, technical, bp)
    assert not eligible_bank({"question_text": "Redis 与 Spring Boot 的项目整合有哪些风险？"}, technical, bp)


@pytest.mark.parametrize(
    "title,jd,seniority,management",
    [
        ("初级测试工程师", "使用 Python 开发自动化测试，与研发负责人协作", "JUNIOR", False),
        ("高级测试工程师", "使用 Python 开发自动化测试", "SENIOR", False),
        ("测试经理", "负责自动化测试和团队资源协调", "SENIOR", True),
        ("Engineering Manager", "Manage a team building Python APIs", "SENIOR", True),
    ],
)
def test_management_questions_follow_role_not_just_seniority(title, jd, seniority, management):
    bp = blueprint(title=title, jd=jd, seniority=seniority)
    assert bp["management_role"] is management
    general = next(slot for slot in planning_slots(bp, 10) if slot["category"] == "general")
    assert ("团队管理" in general["evaluation_objective"]) is management


def test_non_software_role_still_has_role_specific_professional_questions():
    bp = blueprint(
        "工作经历\n2024.01-至今 丙科技有限公司\n负责销售和客户关系维护",
        title="销售专员",
        jd="维护客户关系；分析销售漏斗；推动签约",
        seniority="JUNIOR",
    )
    slots = planning_slots(bp, 10)
    technical = [slot for slot in slots if slot["category"] == "technical"]
    assert technical and all("维护客户关系" in slot["keywords"] for slot in technical)
    assert "Redis" not in str(generated_plan(bp))


def test_resume_with_unclear_timeline_is_used_as_context_without_inventing_employers():
    bp = blueprint("负责 Python API 和数据库索引优化")
    q = generated_plan(bp)["questions"][0]
    assert q["category"] == "career_overview" and q["source"] == "resume"
    assert q["company"] is None and q["resume_evidence"] == ["负责 Python API 和数据库索引优化"]
    assert "简历" in q["text"]


def test_long_jd_evidence_remains_within_the_existing_question_contract():
    jd = "负责服务性能优化和跨团队协作" * 100 + "；负责 Python API 开发"
    plan = generated_plan(blueprint(jd=jd))
    assert all(q["jd_evidence"] in jd and len(q["jd_evidence"]) <= 1000 for q in plan["questions"])
    Plan.model_validate(plan)


@pytest.mark.parametrize("mode", ["TEXT", "VOICE", "VIDEO"])
def test_all_modes_share_the_same_source_backed_planner(client, mode):
    headers, _ = login(client)
    runtime = client.app.state.runtime
    runtime.provider = SpeechFixture()
    ticket = upload(
        client,
        headers,
        document_bytes(*RESUME.splitlines()),
        {"filename": "synthetic.docx", "content_type": MIME},
        resume=True,
    )
    jid = data(
        client.post(
            "/api/v1/job-profiles",
            headers=headers,
            json={"job_title": "Python 后端工程师", "jd_text": JD, "seniority": "SENIOR"},
        )
    )["id"]
    created = data(
        client.post(
            "/api/v1/interviews",
            headers={**headers, "Idempotency-Key": "planned"},
            json={
                "job_profile_id": jid,
                "resume_asset_id": ticket["resume_id"],
                "config": {"mode": mode, "duration_minutes": 30, "question_count": 10},
            },
        )
    )
    row = data(client.get("/api/v1/interviews/" + created["interview_id"], headers=headers))
    assert row["status"] == "READY", row
    plan = row["plan"]
    assert plan["resume_analysis"]["recent_company"] == "丙科技有限公司"
    assert Counter(q["company"] for q in plan["questions"] if q["category"] == "work_experience") == {
        "丙科技有限公司": 3,
        "乙科技有限公司": 1,
    }
    assert row["current_question"]["question"] == plan["questions"][0]["text"]
    if mode != "TEXT":
        assert row["current_question"]["question_audio"]["download_url"]
    with runtime.db.session() as db:
        stored = db.scalar(select(InterviewPlan).where(InterviewPlan.interview_id == row["id"]))
        assert stored.prompt_version == "2.1"


def test_dynamic_followup_receives_active_objective_directions_and_actual_answer(client):
    headers, _ = login(client)
    seen = []

    class FollowingModel(MockProvider):
        def invoke(self, operation, payload, schema):
            result = super().invoke(operation, payload, schema)
            if operation == "decision":
                seen.append(payload)
                result["data"].update(
                    action="FOLLOW_UP", question="你刚才提到 Redis，具体在哪个场景使用，如何验证缓存一致性？"
                )
            return result

    client.app.state.runtime.provider = FollowingModel()
    row = interview(client, headers, config={"allow_follow_up": True})
    path = "/api/v1/interviews/" + row["id"]
    data(client.post(path + "/start", headers=headers))
    answer = "在相关项目中使用 Redis 缓存热点数据，效果有所提升。"
    data(
        client.post(
            path + "/turns/" + row["current_question"]["id"] + "/submit",
            headers={**headers, "Idempotency-Key": "follow"},
            json={"text": answer},
        )
    )
    updated = data(client.get(path, headers=headers))
    # The opening chronology counts as an experience question, so move to a role
    # question before allowing another experience followup to exceed 50%.
    assert updated["current_question"]["turn_type"] == "QUESTION"
    data(client.post(path + "/turns/" + updated["current_question"]["id"] + "/submit",
                     headers={**headers, "Idempotency-Key": "follow-role"}, json={"text": answer}))
    updated = data(client.get(path, headers=headers))
    assert updated["current_question"]["turn_type"] == "FOLLOW_UP"
    assert "Redis" in updated["current_question"]["question"]
    assert seen[0]["answer"] == answer
    assert seen[0]["current_question_plan"]["follow_up_directions"]
    assert seen[0]["current_question_plan"]["evaluation_objective"]
    assert updated["current_question"]["main_index"] == 1


def test_opening_answer_replans_pending_slots_using_project_evidence(client):
    headers, _ = login(client)
    row = interview(client, headers, job(client, headers), config={"question_count": 5})
    path = "/api/v1/interviews/" + row["id"]
    assert row["plan"]["questions"][2]["category"] == "jd_match"
    data(client.post(path + "/start", headers=headers))
    answer = (
        "我是应届生，没有工作经历，在毕业设计中完成了一个 Python 项目，个人负责接口开发、测试和性能验证。"
    )
    for index in range(3):
        row = data(client.get(path, headers=headers))
        data(
            client.post(
                path + "/turns/" + row["current_question"]["id"] + "/submit",
                headers={**headers, "Idempotency-Key": f"replan-{index}"},
                json={"text": answer},
            )
        )
    updated = data(client.get(path, headers=headers))
    question = updated["plan"]["questions"][3]
    assert question["category"] == "work_experience" and question["company"] is None
    assert question["source"] == "answer" and question["resume_evidence"] == [answer]
    assert "公司" not in question["text"]


@pytest.mark.parametrize("operation", ["plan", "question", "decision"])
def test_interview_system_policy_is_operation_scoped(operation):
    prompt = system_prompt(operation)
    assert "最近公司30%" in prompt and "不是评分权重" in prompt
    assert "follow_up_directions" in prompt and "不编造" in prompt
    assert "最近公司30%" not in system_prompt("report")


@pytest.mark.parametrize("gateway", [False, True])
def test_http_and_qwen_compatible_requests_include_the_planner_policy(monkeypatch, gateway):
    calls = []

    def post(url, **kwargs):
        calls.append(kwargs["json"])
        return httpx.Response(
            200,
            json={
                "data": {"questions": []},
                "usage": {},
                "choices": [{"message": {"content": '{"questions":[]}'}}],
            },
        )

    monkeypatch.setattr(httpx, "post", post)
    settings = Settings(_env_file=None, provider_url="https://example.invalid", provider_model="test-model")
    provider = HTTPProvider(settings) if gateway else CompatibleProvider(settings, None)
    provider.invoke("plan", {}, Plan.model_json_schema())
    prompt = calls[0]["system_prompt"] if gateway else calls[0]["messages"][0]["content"]
    assert "最近公司30%" in prompt and "planning_slots" in prompt
