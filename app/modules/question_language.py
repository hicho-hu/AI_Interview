"""Conservative Chinese prompt detection; technical identifiers may remain English."""

import re

ENGLISH_PROMPT = re.compile(
    r"^\s*(?:(?:Q\s*)?\d+[.):：、-]?\s*)?(?:what|how|why|when|where|which|who|explain|describe|"
    r"implement|design|compare|discuss|define|write|list|tell\s+me|give\s+an?\s+example|can\s+you|"
    r"is|are|does|do|should|could|would)\b", re.I)


def is_chinese_question(text):
    value = re.sub(r"https?://\S+|```.*?```", " ", text or "", flags=re.S).strip()
    if ENGLISH_PROMPT.match(value):
        return False
    chinese = len(re.findall(r"[\u3400-\u4dbf\u4e00-\u9fff]", value))
    words = len(re.findall(r"[A-Za-z]+(?:[-_][A-Za-z]+)*", value))
    return chinese >= 2 and chinese >= words
