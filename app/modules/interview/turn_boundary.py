"""Conservative semantic end-of-answer detection, separate from answer evaluation."""

import hashlib
import re
import time

from app.core.errors import BusinessError, require
from app.modules.identity.service import IdentityService
from app.modules.interview.service import InterviewService
from app.modules.shared import Service
from app.schemas.turn_boundary import TurnBoundaryDecision

PUNCTUATION = " \t\r\n，。！？、；：,.!?;:…"
FILLER = re.compile(r"^(?:嗯|呃|额|啊|哦|唔|那个|这个|就是|然后|好的|好|对|是的|um|uh|erm|well|okay|ok|yes|so|[\s，。！？,.!?…])+$", re.I)
THINKING = re.compile(r"(?:让我(?:再)?想(?:一)?(?:下|想)|我(?:再)?想(?:一)?(?:下|想)|我思考一下|稍等(?:一)?下|等我一下|我还没(?:说|讲|回答)完|还没有(?:说|讲|回答)完|let me think|give me a moment|i(?:'m| am) still thinking)$", re.I)
UNFINISHED = re.compile(r"(?:因为|所以说|然后|但是|比如|例如|首先|其次|最后一点是|第一(?:点)?|第二(?:点)?|第三(?:点)?|分别是|包括以下|我接下来|我想补充|具体来说|也就是说|举个例子|because|and then|for example|firstly|secondly|such as|which means|but|and|or)$", re.I)
EXPLICIT_END = re.compile(r"^(?:(?:好|好的|嗯)[，,\s]*)?(?:我的回答(?:就)?到这里|(?:我)?(?:回答|介绍|讲述|说明|说|讲)(?:已经)?完(?:毕|了)|以上就是我的回答|这就是我的回答|暂时没有(?:其他)?补充|我没有(?:其他)?补充|that(?:'s| is) (?:all|my answer)|i(?:'m| am) done)(?:[，,\s]*(?:谢谢|thank you))?$", re.I)
NARRATIVE = re.compile(r"项目|经历|案例|过程|介绍|举例|如何|怎么|为什么|describe|experience|example|how|why", re.I)


def speech_state(text):
    """ASR punctuation is not evidence of completion; unfinished tails always win."""
    tail = text.rstrip(PUNCTUATION)
    sentence = re.split(r"[。！？.!?\n]", tail)[-1].strip(PUNCTUATION)
    if not tail or FILLER.fullmatch(tail):
        return "WAIT"
    if THINKING.search(tail) or UNFINISHED.search(tail):
        return "WAIT"
    if EXPLICIT_END.fullmatch(sentence):
        return "FINISHED"
    return "CHECK"


class TurnBoundaryService(Service):
    def check(self, interview_id, turn_id, data):
        interviews = InterviewService(self.rt, self.db, self.uid, self.rid)
        row = interviews.get(interview_id)
        turn = interviews.current(row)
        require(row.mode in ("VOICE", "VIDEO") and row.status == "IN_PROGRESS"
                and turn and turn.id == turn_id and turn.status == "WAITING_ANSWER",
                "INTERVIEW_INVALID_STATE", "当前轮次不可判断作答结束", 409)
        IdentityService(self.rt, self.db, self.uid).require_consents("PRIVACY", "TERMS", "AI_PROCESSING", "MICROPHONE")
        question_turn = interviews.supplement_parent(row, turn, data.supplement_to_turn_id) if data.supplement_to_turn_id else turn
        text = data.transcript.strip()
        result = {"revision": data.revision, "complete": False, "available": True, "wait_ms": 1200}
        if (data.silence_ms < 400 and not data.proactive) or speech_state(text) == "WAIT":
            return result
        if speech_state(text) == "FINISHED":
            return {**result, "complete": True, "wait_ms": 400}
        # The cache contains no raw transcript; the encrypted value is only a small
        # validated decision. Ownership/state and consents are rechecked on every hit.
        digest = hashlib.sha256((text + "\0" + question_turn.id).encode()).hexdigest()
        key = f"turn-boundary:{self.uid}:{turn.id}:{digest}"
        cached = self.rt.cache.get(key)
        if cached:
            return {**self.decrypt_json(cached), "revision": data.revision}
        # Speculative checks cannot consume the budget reserved for the actual
        # acoustic pause at the end of a long answer.
        lane, limit = ("preview", 12) if data.proactive else ("pause", 8)
        require(self.rt.cache.hit(f"turn-boundary-rate:{self.uid}:{lane}:{int(time.time() // 60)}", limit),
                "RATE_LIMITED", "作答结束判断过于频繁，请继续作答或确认提交", 429)

        def validate(value):
            ending = value["ending"].strip()
            require(not value["complete"] or (ending.strip(PUNCTUATION) and text.endswith(ending)),
                    "AI_OUTPUT_INVALID", "结束判断必须引用当前回答末尾原文", 502)

        try:
            decision = self.rt.ai(
                self.db, self.uid, "turn_boundary",
                {"question": self.rt.security.decrypt(question_turn.question_encrypted), "transcript": text,
                 "language": row.config_json["language"]},
                TurnBoundaryDecision, interview_id=row.id, turn_id=turn.id, request_id=self.rid, validate=validate,
            )
            result["complete"] = decision["complete"] and decision["confidence"] >= 0.9
            question = self.rt.security.decrypt(question_turn.question_encrypted)
            result["wait_ms"] = (1200 if NARRATIVE.search(question) else 800) if decision["confidence"] >= 0.95 else 1500
        except BusinessError:
            # A missing/slow model never turns silence into a completed answer.
            result["available"] = False
        self.rt.cache.put(key, self.encrypt_json(result), 30 if result["available"] else 5)
        return result
