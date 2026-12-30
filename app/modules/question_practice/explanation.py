from app.core.ai_disclosure import disclose_ai_content
from app.core.errors import require
from app.core.security import utcnow
from app.db import question_practice_repository as repo
from app.db.models import Task
from app.modules.identity.service import IdentityService
from app.modules.shared import Service
from app.schemas.question_practice import PracticeExplanation


class PracticeExplanationService(Service):
    def resource(self, sid, lock=False):
        row = repo.owned_session(self.db, sid, self.uid, lock=lock)
        require(row["status"] != "CANCELLED", "RESOURCE_NOT_FOUND", "作答记录不存在", 404)
        require(row["report_encrypted"], "PRACTICE_REPORT_REQUIRED", "复盘完成后可查阅本题讲解", 409)
        return row

    def view(self, row):
        content = self.decrypt_json(row["content_encrypted"], {})
        explanation = disclose_ai_content(content.get("explanation"))
        task = self.db.get(Task, content.get("explanation_task_id")) if content.get("explanation_task_id") else None
        require(not task or task.user_id == self.uid, "RESOURCE_NOT_FOUND", "讲解不存在", 404)
        return {"status": "READY" if explanation else task.status if task else "NOT_REQUESTED",
                "explanation": explanation, "task_id": task.id if task else None}

    def get(self, sid):
        return self.view(self.resource(sid))

    def start(self, sid, key):
        row = self.resource(sid, lock=True)
        def enqueue():
            IdentityService(self.rt, self.db, self.uid).require_consents("PRIVACY", "TERMS", "AI_PROCESSING")
            current = self.view(row)
            if current["status"] not in ("NOT_REQUESTED", "FAILED"):
                return current
            content = self.decrypt_json(row["content_encrypted"], {})
            task = self.task("GENERATE_PRACTICE_EXPLANATION", sid)
            content["explanation_task_id"] = task.id
            sessions = repo.table("question_practice_sessions")
            self.db.execute(sessions.update().where(sessions.c.id == sid).values(
                content_encrypted=self.encrypt_json(content), updated_at=utcnow()))
            self.audit("PRACTICE_EXPLANATION_REQUESTED", sid)
            return {"status": task.status, "explanation": None, "task_id": task.id}
        return self.idem(f"practice:explanation:{sid}", key, {}, enqueue)

    def generate(self, sid, task_id):
        row = repo.owned_session(self.db, sid, self.uid)
        content = self.decrypt_json(row["content_encrypted"], {})
        if row["status"] == "CANCELLED" or content.get("explanation_task_id") != task_id:
            return {"ignored": True}
        if content.get("explanation"):
            return {"status": "READY"}
        IdentityService(self.rt, self.db, self.uid).require_consents("PRIVACY", "TERMS", "AI_PROCESSING")
        questions = [{"round_no": turn["round_no"], "question": turn["question"]} for turn in content["rounds"]]
        expected = {question["round_no"] for question in questions}
        def validate(value):
            actual = [item["round_no"] for item in value["items"]]
            require(len(actual) == len(expected) and set(actual) == expected,
                    "AI_OUTPUT_INVALID", "讲解须覆盖原题及本次所有追问，不能遗漏或新增题目", 502)
        explanation = self.rt.ai(self.db, self.uid, "practice_explanation", {
            "questions": questions, "position_code": content.get("position_code"), "config": {"language": "zh-CN"}},
            PracticeExplanation, request_id=self.rid, validate=validate)
        canonical = {question["round_no"]: question["question"] for question in questions}
        explanation["items"] = [dict(item, question=canonical[item["round_no"]])
                                for item in sorted(explanation["items"], key=lambda item: item["round_no"])]
        explanation = disclose_ai_content({**explanation, "disclaimer": "AI生成的参考讲解，供学习和训练使用，不代表相关公司的官方标准答案。"})
        explanation["generated_at"] = str(utcnow())
        # Merge with the latest encrypted snapshot after the remote call so new
        # cached question audio and privacy deletion cannot be overwritten.
        current = repo.owned_session(self.db, sid, self.uid, lock=True)
        latest = self.decrypt_json(current["content_encrypted"], {})
        if current["status"] == "CANCELLED" or latest.get("explanation_task_id") != task_id:
            return {"ignored": True}
        latest["explanation"] = explanation
        sessions = repo.table("question_practice_sessions")
        self.db.execute(sessions.update().where(sessions.c.id == sid).values(
            content_encrypted=self.encrypt_json(latest), updated_at=utcnow()))
        self.audit("PRACTICE_EXPLANATION_GENERATED", sid)
        return {"session_id": sid, "status": "READY"}
