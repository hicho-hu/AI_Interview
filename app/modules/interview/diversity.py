"""Bounded, source-grounded variation across repeated interviews of one owner."""

import hashlib
import re
from difflib import SequenceMatcher

from app.core.errors import require
from app.modules.interview.planner import grounded_question, validate_question

LENSES = [
    "需求澄清与关键约束", "异常场景与恢复方案", "方案比较与选择依据", "效果指标与验证方法",
    "资源受限时的优先级", "需求变化时的调整", "关键风险与预防措施", "交付质量与验收标准",
    "故障定位的证据链", "可维护性与后续改进", "规模变化后的适用边界", "协作接口与责任划分",
]


def normalized(text):
    text = text.split("\n\n（题目来源：")[0]
    text = re.sub(r"岗位(?:关注点是|要求)[“\"].*?[”\"]", "", text)
    text = re.sub(r"第[\d一二三四五六七八九十]+[题项个]", "", text)
    return re.sub(r"[\W_]+", "", text).casefold()


def repeated(text, previous):
    value = normalized(text)
    for item in previous:
        other = normalized(item)
        if value == other:
            return True
        # Catch small paraphrases without banning an entire technical subject.
        if min(len(value), len(other)) >= 15 and SequenceMatcher(None, value, other, autojunk=False).ratio() >= 0.9:
            return True
    return False


def fresh_grounded(slot, payload, blueprint, previous):
    """Different questions change their assessment lens, not invented experience."""
    start = blueprint.get("variation", {}).get("sequence", 0) + slot["sequence"]
    candidates = []
    for offset in range(len(LENSES)):
        lens = LENSES[(start + offset) % len(LENSES)]
        varied = {**slot, "evaluation_objective": lens}
        candidate = grounded_question(varied, payload)
        # Keep the formal slot allocation/source intact; the question changes lens.
        candidate = validate_question(candidate, slot, blueprint, ())
        candidates.append(candidate)
        if not repeated(candidate["text"], previous):
            return candidate
    # A finite grounded topic may eventually be exhausted. Prefer the least
    # recently encountered variant rather than inventing unrelated experience.
    return max(candidates, key=lambda q: next((i for i, old in enumerate(previous)
                                              if repeated(q["text"], [old])), len(previous)))


def require_fresh(text, previous):
    require(not repeated(text, previous), "AI_OUTPUT_INVALID", "问题与本用户最近面试重复，请更换考察切入点", 502)


def rotate_bank(items, session_id):
    # Rotate only small neighbouring relevance groups, retaining relevance ranking.
    output = []
    for start in range(0, len(items), 5):
        output.extend(sorted(items[start:start + 5], key=lambda item: hashlib.sha256(
            f"{session_id}:{item['id']}".encode()).hexdigest()))
    return output


def experience_slot(slot):
    return slot.get("category") in ("work_experience", "career_overview")


def balance_slot(slot, blueprint, asked):
    if not experience_slot(slot) or (sum(experience_slot(q) for q in asked) + 1) * 2 <= len(asked) + 1:
        return slot
    from app.modules.interview.planner import planning_slots

    available = [q for q in planning_slots(blueprint, max(5, slot["sequence"])) if q["category"] == "jd_match"]
    replacement = available[(slot["sequence"] - 1) % len(available)]
    return {**replacement, "sequence": slot["sequence"], "planner_slot_id": slot["planner_slot_id"] + ":balance"}
