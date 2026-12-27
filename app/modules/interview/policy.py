"""Question limits use observed answers and history, never inferred personality."""

import re
import unicodedata

UNABLE = re.compile(r"(?:不知道|不太清楚|不熟悉|没有(?:做过|用过|相关经验)|不会|不确定|i don.t know|not familiar)", re.I)


def normalized_question(text):
    return re.sub(r"[\W_]+", "", unicodedata.normalize("NFKC", text or "")).lower()


class InterviewPolicyEngine:
    def __init__(self, config, follow_count, clarify_count, history):
        self.config, self.follow_count, self.clarify_count, self.history = config, follow_count, clarify_count, history

    def context(self):
        return {"max_same_topic_followups": min(2, self.config["max_follow_ups"]),
                "remaining_same_topic_followups": max(0, min(2, self.config["max_follow_ups"]) - self.follow_count),
                "instructions": "每轮只问一个核心问题；优先最近一至两家公司和候选人主动提到的技术，"
                "公司经历只限最近一至两家，经历题含追问最多占50%；其余按JD发散考察岗位能力。"
                "不重复本次及此前面试已问的题目；连续无法回答时换一个切入点或进入下一题，不公布评分和答案。"}

    def enforce(self, decision):
        result = dict(decision)
        reason = None
        if result["action"] == "FOLLOW_UP" and (
            not self.config["allow_follow_up"] or self.follow_count >= min(2, self.config["max_follow_ups"])
        ):
            reason = "同一主题的追问次数已达到上限"
        if result["action"] == "CLARIFY" and self.clarify_count >= self.config["max_clarifications"]:
            reason = "澄清次数已达到上限"
        if result["action"] in ("FOLLOW_UP", "CLARIFY"):
            proposed = normalized_question(result.get("question"))
            if proposed and any(proposed == normalized_question(item["question"]) for item in self.history):
                reason = "避免重复已经提出的问题"
            if len(self.history) >= 2 and all(UNABLE.search(item["answer"]) for item in self.history[-2:]):
                reason = "连续两轮已明确无法回答，切换问题"
        if reason:
            result.update(action="NEXT_QUESTION", question=None, reason=reason)
        return result
