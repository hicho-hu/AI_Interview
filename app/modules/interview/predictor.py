"""Versioned, bounded speculative directions. Nothing here submits or speaks a question."""

import hashlib

from app.core.errors import BusinessError, require
from app.modules.identity.service import IdentityService
from app.modules.interview.service import InterviewService
from app.modules.shared import Service
from app.schemas.turn_boundary import AnswerPreview


class FollowupPredictor(Service):
    def key(self, turn_id):
        return f"interview-preview:{self.uid}:{turn_id}"

    def prepare(self, interview_id, turn_id, text, revision):
        interviews = InterviewService(self.rt, self.db, self.uid, self.rid)
        row = interviews.get(interview_id)
        turn = interviews.current(row)
        require(row.status == "IN_PROGRESS" and turn and turn.id == turn_id and turn.status == "WAITING_ANSWER",
                "INTERVIEW_INVALID_STATE", "当前轮次不可预分析", 409)
        require(len(text) >= 40, "AI_PREVIEW_TOO_SHORT", "稳定回答尚不足以预分析", 409)
        IdentityService(self.rt, self.db, self.uid).require_consents("PRIVACY", "TERMS", "AI_PROCESSING", "MICROPHONE")
        cached = self.snapshot(turn_id, text)
        if cached:
            return cached
        require(self.rt.cache.hit(f"interview-preview-limit:{self.uid}:{turn_id}", 6, 600),
                "RATE_LIMITED", "本轮预分析已达到上限", 429)

        def validate(value):
            require(all(item["evidence"] in text for item in value["candidates"]),
                    "AI_OUTPUT_INVALID", "追问方向必须有当前回答原文依据", 502)
            require(all(word.lower() in text.lower() for word in value["keywords"]),
                    "AI_OUTPUT_INVALID", "预分析关键词必须来自回答原文", 502)

        try:
            content = self.rt.ai(
                self.db, self.uid, "interview_preview",
                {"question": self.rt.security.decrypt(turn.question_encrypted), "answer": text,
                 "language": row.config_json["language"]}, AnswerPreview,
                interview_id=row.id, turn_id=turn.id, request_id=self.rid, validate=validate,
            )
        except BusinessError:
            return None
        snapshot = {"revision": revision, "text_hash": hashlib.sha256(text.encode()).hexdigest(),
                    "content": content, "text_length": len(text)}
        self.rt.cache.put(self.key(turn.id), self.encrypt_json(snapshot), 180)
        return snapshot

    def snapshot(self, turn_id, final_text):
        value = self.rt.cache.get(self.key(turn_id))
        result = self.decrypt_json(value) if value else None
        # Any correction, extension, or new answer invalidates all old directions.
        return result if result and result["text_hash"] == hashlib.sha256(final_text.encode()).hexdigest() else None
