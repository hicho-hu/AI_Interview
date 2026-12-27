"""Source-backed interview blueprints, shared by text, voice and video sessions."""

import hashlib
import math
import re
from collections import Counter

from app.core.errors import require

VERSION = "2.1"
WEIGHTS = {"recent_company": 30, "previous_company": 15, "jd_match": 25, "technical": 20, "general": 10}
TECHNOLOGIES = {
    "Redis": ("redis",),
    "MySQL": ("mysql",),
    "Kafka": ("kafka",),
    "Spring Cloud": ("spring cloud", "springcloud"),
    "Spring Boot": ("spring boot", "springboot"),
    "Python": ("python",),
    "Java": ("java",),
    "JavaScript": ("javascript",),
    "TypeScript": ("typescript",),
    "Go": ("golang", "go"),
    "C++": ("c++",),
    "React": ("react",),
    "Vue": ("vue", "vue.js"),
    "FastAPI": ("fastapi",),
    "Django": ("django",),
    "Flask": ("flask",),
    "PostgreSQL": ("postgresql", "postgres"),
    "MongoDB": ("mongodb",),
    "Elasticsearch": ("elasticsearch",),
    "Docker": ("docker",),
    "Kubernetes": ("kubernetes", "k8s"),
    "Linux": ("linux",),
    "SQL": ("sql",),
    "RAG": ("rag", "检索增强生成"),
    "LLM": ("llm", "大语言模型", "大模型"),
    "Selenium": ("selenium",),
    "Playwright": ("playwright",),
    "pytest": ("pytest",),
    "JMeter": ("jmeter",),
    "CI/CD": ("ci/cd", "持续集成"),
    "自动化测试": ("自动化测试",),
    "性能测试": ("性能测试",),
    "接口测试": ("接口测试",),
    "微服务": ("微服务", "microservices"),
}
ANGLES = [
    "职责与个人贡献",
    "核心项目与业务价值",
    "复杂问题定位",
    "方案与技术取舍",
    "成果及验证依据",
    "项目架构与边界",
    "改进与复盘",
]
FOLLOWUPS = ["个人行动", "方案选择", "核心难点", "验证方法", "效果与指标", "边界条件"]
TECH_FOLLOWUPS = {
    "Redis": ["应用场景", "缓存一致性", "缓存击穿与雪崩", "过期策略", "效果验证"],
    "MySQL": ["慢SQL定位", "执行计划", "索引设计", "事务边界", "优化前后对比"],
    "Kafka": ["消息可靠性", "消费幂等", "顺序保证", "积压处理", "故障验证"],
    "Python": ["异步调度机制", "I/O与计算边界", "并发安全", "性能验证"],
    "RAG": ["检索召回", "切分与重排", "评估集与准确率", "幻觉控制", "延迟和成本取舍"],
    "Spring Cloud": ["服务发现", "调用与治理", "超时和熔断", "故障边界", "效果验证"],
    "自动化测试": ["平台架构", "技术选型", "覆盖率", "执行效率", "投入与收益验证"],
}


def has_skill(text, skill):
    return any(
        re.search(r"(?<![A-Za-z0-9])" + re.escape(alias) + r"(?![A-Za-z0-9])", text, re.I)
        for alias in TECHNOLOGIES.get(skill, (skill,))
    )


def skills_in(text, extra=()):
    return [name for name in dict.fromkeys([*TECHNOLOGIES, *extra]) if has_skill(text, name)]


def _evidence(text, keyword=None):
    lines = [line.strip() for line in re.split(r"[\n；;]", text) if line.strip()]
    if keyword:
        found = next((line for line in lines if has_skill(line, keyword)), None)
        if found:
            return found[:1000]
    return (lines[0] if lines else text)[:1000]


def _allocate(count, weights, latest, previous):
    total = sum(weights.values())
    ideal = {key: count * weight / total for key, weight in weights.items()}
    upper = {key: count for key in weights}
    upper["technical"] = min(2, count)
    if count <= 12:
        upper["previous_company"] = 2
        if count >= 8:
            upper["recent_company"] = 4
    quotas = {key: min(upper[key], math.floor(value)) for key, value in ideal.items()}
    while sum(quotas.values()) < count:
        candidates = [key for key in weights if weights[key] and quotas[key] < upper[key]]
        key = max(candidates, key=lambda key: (ideal[key] - quotas[key], weights[key]))
        quotas[key] += 1
    lower = {key: 0 for key in weights}
    lower["technical"] = min(2 if count >= 8 else 1, count - 1)
    lower["recent_company"] = 3 if latest and count >= 8 else int(bool(latest))
    lower["previous_company"] = int(bool(previous) and count >= 5)
    lower["general"] = int(count >= 8)
    for key, minimum in lower.items():
        while quotas[key] < minimum:
            donors = [item for item in quotas if quotas[item] > lower[item] and item != key]
            if not donors:
                break
            donor = max(donors, key=lambda item: quotas[item] - ideal[item])
            quotas[donor] -= 1
            quotas[key] += 1
    # Work experience is capped at half of the main questions, including small plans.
    while quotas["recent_company"] + quotas["previous_company"] > count // 2:
        donor = max(("recent_company", "previous_company"), key=lambda item: quotas[item])
        quotas[donor] -= 1
        recipient = max(("jd_match", "technical", "general"),
                        key=lambda item: (ideal[item] - quotas[item]) if quotas[item] < upper[item] else -1000)
        quotas[recipient] += 1
    return quotas


def build_blueprint(career, job_title, jd, profile, seniority, config, variation=None):
    variation = variation or {}
    rotation = variation.get("sequence", 0)
    raw = career.get("resume_excerpt", "")
    resume = career.get("resume") or {}
    employers = [
        item
        for item in career.get("recent_employers", [])
        if item.get("company")
        and item["company"] in raw
        and all(quote in raw for quote in item.get("evidence", []))
    ][:2]
    overview = career.get("career_overview", "")
    denied_work = bool(
        re.search(
            r"没有(?:全职)?工作(?:经验|经历)|无工作经历|应届|no (?:work|employment) experience",
            overview,
            re.I,
        )
    )
    project_experience = re.search(
        r"(?:做过|完成|负责|参与|开发|实习|课程|毕业).{0,20}项目|实习经历|worked on|built|internship",
        overview,
        re.I,
    )
    answer_experience = bool(
        not employers
        and overview
        and (
            project_experience
            or (not denied_work and re.search(r"项目|负责|实习|工作|project|intern|worked", overview, re.I))
        )
    )
    latest = employers[0] if employers else None
    previous = employers[1] if len(employers) > 1 else None
    jd_skills = skills_in(jd)
    jd_skills += [
        skill
        for skill in profile.get("required_skills", [])
        if skill and len(skill) <= 100 and has_skill(jd, skill) and skill not in jd_skills
    ]
    resume_skills = skills_in(raw, jd_skills)
    previous_text = "\n".join(previous.get("evidence", [])) if previous else ""
    competency_terms = profile.get("required_skills", []) + profile.get("competencies", [])
    previous_relevant = bool(
        previous
        and (
            any(has_skill(previous_text, skill) for skill in jd_skills)
            or any(skill and skill in previous_text and skill in jd for skill in competency_terms)
        )
    )
    weights = dict(WEIGHTS)
    latest_available = bool(latest or answer_experience)
    if not latest_available:
        weights = dict(recent_company=0, previous_company=0, jd_match=45, technical=35, general=20)
    elif not previous_relevant:
        weights.update(recent_company=45, previous_company=0)
    if config["interview_type"] == "TECHNICAL":
        donor = "recent_company" if weights["recent_company"] else "jd_match"
        weights[donor] -= 10
        weights["technical"] += 10
    elif config["interview_type"] == "BEHAVIORAL":
        weights["jd_match"] -= 5
        weights["general"] += 5
    count = max(config["question_count"], {15: 5, 30: 10, 45: 12}.get(config["duration_minutes"], 10))
    quotas = _allocate(count, weights, latest_available, previous_relevant)
    targets = [skill for skill in jd_skills if skill in resume_skills] + [
        skill for skill in jd_skills if skill not in resume_skills
    ]
    targets += [
        skill
        for skill in profile.get("required_skills", [])
        if skill and len(skill) <= 100 and skill in jd and skill not in targets
    ]
    if not targets:
        targets = [_evidence(jd)[:100]]
    shift = rotation % len(targets)
    targets = targets[shift:] + targets[:shift]
    management = bool(
        re.search(r"经理|主管|总监|管理岗|负责人|manager|head of|director|team lead", job_title, re.I)
        or re.search(r"团队管理|管理.{0,8}团队|带领.{0,8}团队|manage.{0,15}team", jd, re.I)
    )
    requirements = [
        item.strip(" -•·0123456789.、")[:1000] for item in re.split(r"[\n；;]", jd) if item.strip()
    ][:5]
    competencies = [skill for skill in profile.get("competencies", []) if skill and skill in jd]
    competencies = list(dict.fromkeys(competencies + requirements))[:5]
    context = "\n".join(
        [
            raw,
            str(employers),
            overview if not employers else "",
            job_title,
            jd,
            seniority,
            config["interview_type"],
        ]
    )
    context_id = hashlib.sha256((context + str(variation.get("session_id", ""))).encode()).hexdigest()[:16]
    return {
        "version": VERSION,
        "variation": variation,
        "base_weights": dict(WEIGHTS),
        "effective_weights": weights,
        "target_question_count": count,
        "initial_question_count": config["question_count"],
        "quotas": quotas,
        "context_id": context_id,
        "employers": employers,
        "excluded_employers": career.get("excluded_employers", []),
        "previous_relevant": previous_relevant,
        "answer_experience": answer_experience,
        "no_employment_declared": denied_work,
        "technical_targets": targets,
        "resume_skills": resume_skills,
        "jd_skills": jd_skills,
        "management_role": management,
        "seniority": seniority,
        "language": config["language"],
        "difficulty": config["difficulty"].lower(),
        "job_title": job_title,
        "core_competencies": competencies,
        "jd_requirements": requirements,
        "resume_projects": [item for item in resume.get("projects", []) if item in raw][:8],
        "resume_text": raw,
        "career_overview": overview,
        "jd_text": jd,
    }


def planning_slots(blueprint, count):
    quotas = dict(blueprint["quotas"])
    order = [
        "recent_company",
        "technical",
        "recent_company",
        "jd_match",
        "previous_company",
        "recent_company",
        "technical",
        "previous_company",
        "jd_match",
        "general",
    ]
    buckets = []
    if not blueprint["employers"] and not blueprint["answer_experience"]:
        buckets.append("jd_match")
        quotas["jd_match"] -= 1
    for preferred in order:
        if quotas[preferred] > 0:
            buckets.append(preferred)
            quotas[preferred] -= 1
    while sum(quotas.values()) > 0:
        key = max(quotas, key=quotas.get)
        buckets.append(key)
        quotas[key] -= 1
    # Extra time extends the interview without returning to unrelated trivia.
    while len(buckets) < count:
        coverage = Counter(buckets)
        eligible = [
            key
            for key, weight in blueprint["effective_weights"].items()
            if weight and (key != "technical" or coverage[key] < 2)
        ]
        if coverage["recent_company"] + coverage["previous_company"] >= (len(buckets) + 1) // 2:
            eligible = [key for key in eligible if key not in ("recent_company", "previous_company")]
        key = max(eligible, key=lambda key: blueprint["effective_weights"][key] / (coverage[key] + 1))
        buckets.append(key)
    # Start with a role question when a resume is available, then alternate.
    if blueprint["employers"] or blueprint["answer_experience"]:
        experience = [key for key in buckets if key in ("recent_company", "previous_company")]
        others = [key for key in buckets if key not in ("recent_company", "previous_company")]
        buckets = []
        while others or experience:
            if others:
                buckets.append(others.pop(0))
            if experience:
                buckets.append(experience.pop(0))
    rotation = blueprint.get("variation", {}).get("sequence", 0)
    seen, slots = Counter(), []
    for index, bucket in enumerate(buckets[:count]):
        occurrence = seen[bucket]
        seen[bucket] += 1
        company, evidence, source = None, [], "jd"
        category = "work_experience" if bucket in ("recent_company", "previous_company") else bucket
        keyword = blueprint["technical_targets"][occurrence % len(blueprint["technical_targets"])]
        jd_evidence = _evidence(blueprint["jd_text"], keyword if bucket == "technical" else None)
        if category == "work_experience":
            employer = (
                next(iter(blueprint["employers"]), None)
                if bucket == "recent_company"
                else blueprint["employers"][1]
            )
            if employer:
                company = employer["company"]
                evidence = employer["evidence"][:8]
                source = "resume"
            else:
                evidence = [blueprint["career_overview"][:1000]]
                source = "answer"
            keywords = [company] if company else []
            angles = (
                ANGLES if bucket == "recent_company" else ["岗位相关项目与能力成长", "职责变化与方案取舍"]
            )
            objective = angles[(occurrence + rotation) % len(angles)]
            keywords += [objective, "个人贡献", "验证结果"]
        elif bucket == "technical":
            source = "resume" if has_skill(blueprint["resume_text"], keyword) else "jd"
            evidence = [_evidence(blueprint["resume_text"], keyword)] if source == "resume" else []
            keywords = [keyword, "原理", "边界", "权衡", "验证"]
            angle = ["原理与应用取舍", "复杂故障与效果验证", "约束变化与方案调整", "风险边界与验证依据"][(occurrence + rotation) % 4]
            objective = f"考察{keyword}的{angle}"
        elif bucket == "general":
            objective = (
                "团队管理与资源协调"
                if blueprint["management_role"]
                else (
                    "沟通协作与问题解决"
                    if blueprint["seniority"] == "JUNIOR"
                    else "技术决策、复杂问题解决与项目推动"
                )
            )
            objective += "：" + ["协作分歧的处理", "约束条件下的决策", "结果验证与复盘", "优先级调整", "信息不完整时的判断"][(occurrence + rotation) % 5]
            keywords = [objective, "个人行动", "结果验证"]
        else:
            objective = ["核心任务的方案设计", "关键约束下的优先级", "风险边界与质量保障", "效果验证与持续改进", "异常场景的恢复处理", "需求变化时的方案调整", "资源限制与成本权衡", "交付验收与质量标准", "规模变化后的适用边界", "关键步骤的验证证据", "协作接口和责任划分", "可维护性与改进空间"][(occurrence + rotation) % 12]
            jd_evidence = blueprint["jd_requirements"][(occurrence + rotation) % len(blueprint["jd_requirements"])]
            keywords = [blueprint["job_title"], jd_evidence[:100], "具体行动"]
        if index == 0 and not blueprint["employers"] and not blueprint["answer_experience"]:
            category, objective = (
                "career_overview",
                "确认最近任职时间、职责与代表项目；没有工作经历则确认实习或学习项目",
            )
            keywords = ["最近两家公司", "就职时间", "职责", "代表项目"]
            if blueprint["resume_text"]:
                source, evidence = "resume", [_evidence(blueprint["resume_text"])]
        slots.append(
            {
                "sequence": index + 1,
                "planner_slot_id": f"{blueprint['context_id']}:{index + 1}",
                "allocation_bucket": bucket,
                "category": category,
                "company": company,
                "source": source,
                "keywords": keywords[:8],
                "evaluation_objective": objective,
                "follow_up_directions": (
                    TECH_FOLLOWUPS.get(keyword, [keyword, "应用场景", "原理与取舍", "失败边界", "验证方法"])
                    if category == "technical"
                    else list(FOLLOWUPS)
                ),
                "difficulty": blueprint["difficulty"],
                "resume_evidence": evidence,
                "jd_evidence": jd_evidence,
            }
        )
    return slots


def validate_question(question, slot, blueprint, previous=()):
    text = question["text"]
    require(not any(company in text.split("\n\n（题目来源：")[0]
                    for company in blueprint.get("excluded_employers", [])),
            "AI_OUTPUT_INVALID", "工作经历问题不得回溯到最近两家以外的公司", 502)
    require(question["jd_evidence"] in blueprint["jd_text"], "AI_OUTPUT_INVALID", "问题缺少 JD 原文依据", 502)

    def normalize(value):
        return re.sub(r"[\W_]+", "", value.split("\n\n（题目来源：")[0]).casefold()

    require(
        normalize(text) not in {normalize(item) for item in previous}, "AI_OUTPUT_INVALID", "问题重复", 502
    )
    if slot["company"]:
        require(slot["company"] in text, "AI_OUTPUT_INVALID", "经历问题未聚焦指定的最近公司", 502)
    if slot["category"] == "technical":
        target = slot["keywords"][0]
        require(has_skill(text, target), "AI_OUTPUT_INVALID", "专业问题未考察规划的岗位技能", 502)
    claiming_experience = re.search(
        r"你曾|你已|你负责的|你使用过|你.{0,8}(?:使用|采用|搭建|负责)了|简历.{0,12}(?:提到|使用|列出)|your (?:previous|past)|you (?:used|implemented)",
        text,
        re.I,
    )
    if slot["source"] == "jd":
        unsupported = set(skills_in(text, blueprint["jd_skills"])) - set(blueprint["resume_skills"])
        require(
            not (unsupported and claiming_experience),
            "AI_OUTPUT_INVALID",
            "不得将 JD 技术假设为候选人的既有经历",
            502,
        )
    if slot["source"] == "resume":
        if slot["category"] == "work_experience":
            employer_skills = set(skills_in("\n".join(slot["resume_evidence"]), blueprint["jd_skills"]))
            allowed = employer_skills | set(blueprint["jd_skills"])
            require(
                not (set(skills_in(text, blueprint["jd_skills"])) - allowed),
                "AI_OUTPUT_INVALID",
                "不得将其他公司的技术经历移用于当前公司",
                502,
            )
            require(
                not (claiming_experience and set(skills_in(text, blueprint["jd_skills"])) - employer_skills),
                "AI_OUTPUT_INVALID",
                "不得将JD技能描述为该公司的已知实践",
                502,
            )
        # Catch explicit invented project assertions in addition to source-bound metadata.
        projects = re.findall(
            r"(?:负责|参与|建设|搭建|开发)(?:了|过|的)?[“\"]?([\u4e00-\u9fffA-Za-z0-9_-]{2,24}(?:系统|平台))",
            text,
        )
        require(
            all(project in blueprint["resume_text"] for project in projects),
            "AI_OUTPUT_INVALID",
            "问题包含简历未出现的项目",
            502,
        )
    data = dict(question)
    data.update(
        {key: value for key, value in slot.items() if key not in ("allocation_bucket", "jd_evidence")}
    )
    directions = question.get("follow_up_directions") or []
    allowed_skills = set(
        blueprint["jd_skills"] + blueprint["resume_skills"] + skills_in(blueprint["career_overview"])
    )
    if directions:
        require(
            not (set(skills_in(" ".join(directions), blueprint["jd_skills"])) - allowed_skills),
            "AI_OUTPUT_INVALID",
            "追问方向包含无依据的技术",
            502,
        )
        data["follow_up_directions"] = directions
    data["question_type"] = (
        "岗位能力验证"
        if slot["category"] == "technical" and slot["source"] == "jd"
        else question["question_type"]
    )
    return data


def eligible_bank(item, slot, blueprint):
    if slot["category"] not in ("technical", "jd_match"):
        return False
    text = item["question_text"]
    if slot["category"] == "technical" and not has_skill(text, slot["keywords"][0]):
        return False
    if slot["category"] == "jd_match":
        targets = skills_in(slot["jd_evidence"], blueprint["jd_skills"])
        if not targets or not any(has_skill(text, skill) for skill in targets):
            return False
    if set(skills_in(text, blueprint["jd_skills"])) - set(
        blueprint["jd_skills"] + blueprint["resume_skills"]
    ):
        return False
    if re.search(r"你负责|你曾|你使用|你参与|你的.{0,12}项目|your project|you (?:used|worked)", text, re.I):
        return False
    return True


def annotate_plan(plan, blueprint):
    questions = plan["questions"]
    employers = blueprint["employers"]
    plan["resume_job_matches"] = [
        f"{skill}同时出现在简历事实与目标岗位要求中"
        for skill in blueprint["jd_skills"]
        if skill in blueprint["resume_skills"]
    ][:20]
    plan["position_analysis"] = {
        "target_position": blueprint["job_title"],
        "seniority": blueprint["seniority"],
        "core_competencies": blueprint["core_competencies"],
        "key_technical_skills": blueprint["jd_skills"],
    }
    plan["resume_analysis"] = {
        "recent_company": employers[0]["company"] if employers else None,
        "previous_company": employers[1]["company"] if len(employers) > 1 else None,
        "key_projects": blueprint["resume_projects"],
        "technical_stack": blueprint["resume_skills"],
    }
    planned = planning_slots(blueprint, blueprint["target_question_count"])
    groups = {}
    for slot in planned:
        key = (slot["category"], slot["company"], slot["allocation_bucket"])
        group = groups.setdefault(
            key,
            {
                "category": slot["category"],
                "company": slot["company"],
                "keywords": [],
                "question_objective": slot["evaluation_objective"],
                "priority": "high" if slot["allocation_bucket"] == "recent_company" else "normal",
                "question_count": 0,
            },
        )
        group["question_count"] += 1
        group["keywords"] = list(dict.fromkeys(group["keywords"] + slot["keywords"]))[:8]
    plan["interview_keywords"] = list(groups.values())
    plan["technical_questions"] = [
        {
            "keyword": q["keywords"][0],
            "question": q["text"],
            "source": q["source"],
            "difficulty": q["difficulty"],
            "evaluation_points": q["follow_up_directions"],
        }
        for q in questions
        if q.get("category") == "technical"
    ]
    plan["question_plan"] = [
        {
            "sequence": index + 1,
            "category": q.get("category", "jd_match"),
            "company": q.get("company"),
            "question": q["text"],
            "keywords": q.get("keywords", []),
            "evaluation_objective": q.get("evaluation_objective", q["competency"]),
            "follow_up_directions": q.get("follow_up_directions", []),
            "difficulty": q.get("difficulty", "medium"),
            "source": q.get("source", "jd"),
            "resume_evidence": q.get("resume_evidence", []),
            "jd_evidence": q["jd_evidence"],
        }
        for index, q in enumerate(questions)
    ]
    plan["planning_policy"] = {
        key: blueprint[key]
        for key in (
            "version",
            "base_weights",
            "effective_weights",
            "target_question_count",
            "quotas",
            "context_id",
            "previous_relevant",
            "management_role",
            "no_employment_declared",
        )
    }
    plan["planning_policy"]["weights_usage"] = "question_allocation_only_not_scoring"
    return plan


def grounded_question(slot, payload):
    """Build a source-backed question when a generated slot cannot be accepted."""
    en = payload["config"]["language"] == "en-US"
    title = payload["job_title"]
    evidence = slot["jd_evidence"]
    lens = slot["evaluation_objective"]
    if slot["category"] == "career_overview":
        context = "结合简历，" if slot["source"] == "resume" else ""
        text = (
            f"For the {title} role, briefly introduce your two most recent employers and dates, then discuss {lens} through one relevant project. If new to employment, use an internship or study project."
            if en
            else f"针对{title}岗位，请{context}简要说明最近两家公司的任职时间，再选一段相关经历谈谈{lens}；没有工作经历可结合实习或学习项目。"
        )
    elif slot["category"] == "work_experience":
        company = slot["company"] or (
            "the relevant experience you just described" if en else "你刚才介绍的相关项目或经历"
        )
        text = (
            f"At {company}, discuss {lens} in a real example relevant to this role requirement: {evidence}. What did you do and how did you verify it?"
            if en
            else f"在{company}的相关经历中，请选一个体现{lens}的案例，说明你的行动及依据；岗位关注点是“{evidence}”。"
        )
    elif slot["category"] == "technical":
        skill = slot["keywords"][0]
        if slot["source"] == "resume":
            text = (
                f"Your resume lists {skill}. Discuss {lens} in a role-relevant scenario, with your reasoning and verification. Explain the reasoning without assuming work experience."
                if en
                else f"围绕简历中的{skill}，请从{lens}切入，说明岗位相关场景的处理思路与验证依据，说明判断理由。"
            )
        else:
            text = (
                f"This role requires {skill}. In a hypothetical scenario, discuss {lens}, the solution and its verification without assuming prior experience."
                if en
                else f"目标岗位要求{skill}，请针对假设场景谈谈{lens}，说明方案、取舍与验证；本题不预设你有相关经验。"
            )
    elif slot["category"] == "general":
        text = (
            f"For a hypothetical collaboration or decision-making challenge in the {title} role, discuss {lens}, your approach and how you would evaluate the outcome."
            if en
            else f"假设你在{title}岗位遇到协作或决策难题，请围绕{lens}说明处理思路，以及如何判断处理效果。"
        )
    else:
        text = (
            f"For requirement {evidence}, discuss {lens}, your approach and verification. Label hypothetical scenarios clearly."
            if en
            else f"针对岗位要求“{evidence}”，请设计一个假设场景，围绕{lens}说明处理方案和验证方法。"
        )
    return {
        "text": text,
        "competency": slot["evaluation_objective"][:120],
        "question_type": "经历深挖" if slot["category"] == "work_experience" else "场景分析",
        "jd_evidence": evidence,
    }


def mock_question(slot, payload):
    return grounded_question(slot, payload)
