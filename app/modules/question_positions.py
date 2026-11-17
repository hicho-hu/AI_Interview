"""Conservative position classification before resume-aware question ranking."""

import re

BACKEND_CODES = ["BACKEND_GENERAL", "JAVA_BACKEND", "PYTHON_BACKEND", "GO_BACKEND"]


def recruitment_positions(title, profile=None):
    text = title.casefold()
    if re.search(r"测试|(?<![a-z])qa(?![a-z])|quality assurance", text):
        return ["TEST_LEAD" if re.search(r"负责人|经理|主管|lead|manager", text) else "TEST_ENGINEER"]
    if re.search(r"前端|front[ -]?end|web\s*开发", text):
        return ["FRONTEND"]
    if re.search(r"运维|(?<![a-z])sre(?![a-z])|devops|site reliability", text):
        return ["SRE"]
    if re.search(r"算法|algorithm|机器学习|深度学习|数据科学", text):
        return ["AI_ALGORITHM"]
    if re.search(
        r"(?<![a-z])ai(?![a-z])|大模型|(?<![a-z])llm(?![a-z])|(?<![a-z])rag(?![a-z])|agent|人工智能", text
    ):
        return ["AI_APPLICATION"]
    for pattern, code in (
        (r"python", "PYTHON_BACKEND"),
        (r"java(?!script)", "JAVA_BACKEND"),
        (r"golang|(?<![a-z])go(?![a-z])", "GO_BACKEND"),
        (r"c\+\+|\bc/c", "CPP_ENGINEER"),
    ):
        if re.search(pattern, text):
            return [code]
    if re.search(r"后端|back[ -]?end|服务端|研发|软件.*工程师", text):
        skills = " ".join((profile or {}).get("required_skills", [])).casefold()
        for token, code in (("python", "PYTHON_BACKEND"), ("java", "JAVA_BACKEND"), ("golang", "GO_BACKEND")):
            if re.search(re.escape(token) + ("(?!script)" if token == "java" else ""), skills):
                return [code]
        return ["BACKEND_GENERAL"]
    return []


def question_positions(question, path, options):
    if options.get("question_kind") == "BEHAVIORAL":
        return ["GENERAL"]
    codes = None
    for rule in options.get("position_rules", []):
        if re.search(rule["pattern"], path):
            codes = list(rule["positions"])
            break
    if codes is None:
        codes = list(options.get("position_codes", []))
    if not codes:
        families = options.get("job_families", [])
        mapping = {
            "BACKEND": BACKEND_CODES,
            "FRONTEND": ["FRONTEND"],
            "AI": ["AI_APPLICATION", "AI_ALGORITHM"],
            "SRE": ["SRE"],
            "TEST": ["TEST_ENGINEER", "TEST_LEAD"],
            "CPP": ["CPP_ENGINEER"],
        }
        codes = [code for family in families for code in mapping.get(family, [])]
    # Shared backend documents contain language-specific questions; avoid assigning Java-only questions to Python roles.
    if set(codes) & set(BACKEND_CODES):
        for pattern, code in (
            (
                r"java(?!script)|(?<![a-z])jvm(?![a-z])|spring|mybatis|synchronized|concurrenthashmap",
                "JAVA_BACKEND",
            ),
            (r"python|asyncio|fastapi|(?<![a-z])gil(?![a-z])|pydantic", "PYTHON_BACKEND"),
            (r"golang|goroutine|(?<![a-z])go(?![a-z])", "GO_BACKEND"),
        ):
            if re.search(pattern, question, flags=re.I):
                return [code]
    return list(dict.fromkeys(codes))
