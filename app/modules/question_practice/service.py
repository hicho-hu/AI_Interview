"""Three-round, owner-scoped practice on one approved company question."""

from types import SimpleNamespace

from sqlalchemy import select

from app.core.ai_disclosure import AI_TRAINING_DISCLAIMER, disclose_ai_content
from app.core.errors import require
from app.core.security import new_id, utcnow
from app.core.state import transition
from app.db import question_bank_repository as catalog
from app.db import question_practice_repository as repo
from app.db.models import MediaAsset, Task
from app.db.repository import owned
from app.modules.identity.service import IdentityService
from app.modules.media.service import aware
from app.modules.question_practice.entitlements import PracticeEntitlements
from app.modules.question_practice.speech import practice_closing_text
from app.modules.shared import Service
from app.schemas.contracts import Transcript
from app.schemas.question_practice import PracticeFollowup, PracticeReport


class QuestionPracticeService(Service):
    repo = repo
    report_event = "GENERATE_PRACTICE_REPORT"
    def entitlements(self):
        return PracticeEntitlements(self.rt, self.db, self.uid, self.rid)

    def require_position(self, code):
        positions = {position["code"] for position in catalog.positions(self.db, public=True)}
        require(code and code in positions, "PRACTICE_POSITION_REQUIRED", "请先选择要练习的岗位", 422)

    def companies(self, position):
        self.require_position(position)
        return [
            company
            for company in catalog.companies(self.db, public=True, position_code=position)
            if company["question_count"]
        ]

    def questions(self, company_id, position, page, size):
        self.require_position(position)
        company = catalog.get_company(self.db, company_id)
        require(company and company["status"] == "ACTIVE", "COMPANY_NOT_FOUND", "公司不存在", 404)
        result = catalog.public_company_questions(self.db, company["id"], position, page, size)
        unlocked = repo.unlocked_ids(self.db, self.uid)
        quota = self.entitlements().view()
        first_company, visible = repo.trial_window(
            self.db, position, quota["base_limit"] + quota["reward_unlocks"]
        )
        for item in result["items"]:
            item["unlocked"] = quota["unlimited"] or item["id"] in unlocked
            item["masked"] = not quota["unlimited"] and (
                company["id"] != first_company or item["id"] not in visible
            )
            if item["masked"]:
                item.update(
                    question_text="VIP 专享面试题 · 开通后查看完整题目",
                    source_url=None,
                    attribution=None,
                    skills_json=[],
                    unlocked=False,
                )
        return {
            **result,
            "company": dict(company),
            "entitlements": quota,
            "trial_company_id": first_company,
            "trial_question_limit": quota["base_limit"] + quota["reward_unlocks"],
        }

    def view(self, row):
        content = self.decrypt_json(row["content_encrypted"], {})
        task = self.db.get(Task, row["report_task_id"]) if row.get("report_task_id") else None
        return {
            **{
                key: row[key]
                for key in (
                    "id",
                    "question_id",
                    "company_id",
                    "status",
                    "max_rounds",
                    "created_at",
                    "completed_at",
                )
            },
            "question": content.get("question"),
            "company": content.get("company"),
            "rounds": content.get("rounds", []),
            "closing_message": practice_closing_text() if row["status"] in ("FINISHING", "COMPLETED", "REPORT_FAILED") else None,
            "position_code": content.get("position_code"),
            "report": disclose_ai_content(self.decrypt_json(row["report_encrypted"])),
            "report_task": {"id": task.id, "status": task.status, "retry_count": task.retry_count,
                            "error_code": task.error_code} if task and task.user_id == self.uid else None,
            "voice_enabled": self.entitlements().rules()["voice_enabled"],
        }

    def start(self, data, key):
        repo.lock_owner(self.db, self.uid)

        def create():
            self.require_position(data.position_code)
            rules = self.entitlements().rules()
            require(rules["enabled"], "PRACTICE_DISABLED", "真题实操暂未开放", 409)
            question = repo.eligible_question(self.db, data.question_id, data.company_id, data.position_code)
            require(question, "QUESTION_NOT_AVAILABLE", "该公司题目尚未发布或暂不可用", 404)
            quota = self.entitlements().view()
            trial_company, visible = repo.trial_window(
                self.db, data.position_code, quota["base_limit"] + quota["reward_unlocks"]
            )
            require(
                quota["unlimited"] or (data.company_id == trial_company and data.question_id in visible),
                "QUESTION_VIP_REQUIRED",
                "此题为VIP专享，开通后可查看并作答",
                403,
            )
            IdentityService(self.rt, self.db, self.uid).require_consents("PRIVACY", "TERMS", "AI_PROCESSING")
            self.entitlements().unlock(data.question_id)
            table = self.repo.table("question_practice_sessions")
            active = (
                self.db.execute(
                    select(table)
                    .where(
                        table.c.user_id == self.uid,
                        table.c.question_id == data.question_id,
                        table.c.company_id == data.company_id,
                        table.c.status == "IN_PROGRESS",
                    )
                    .order_by(table.c.created_at.desc())
                    .limit(1)
                )
                .mappings()
                .first()
            )
            if active and not data.restart:
                return self.view(active)
            company = dict(catalog.get_company(self.db, data.company_id))
            content = {
                "position_code": data.position_code,
                "question": {
                    key: question[key]
                    for key in ("question_text", "question_type", "source_url", "attribution", "license_type")
                },
                "company": {key: company[key] for key in ("id", "name", "code")},
                "rounds": [{"round_no": 1, "question": question["question_text"], "answer": None}],
                "transcripts": {},
            }
            sid = new_id()
            self.db.execute(
                table.insert().values(
                    id=sid,
                    user_id=self.uid,
                    question_id=data.question_id,
                    company_id=data.company_id,
                    status="IN_PROGRESS",
                    max_rounds=rules["max_rounds"],
                    rule_version=rules["version"],
                    content_encrypted=self.encrypt_json(content),
                )
            )
            self.audit("QUESTION_PRACTICE_STARTED", sid)
            return self.view(self.repo.owned_session(self.db, sid, self.uid))

        return self.idem("practice:start", key, data.model_dump(), create)

    def audio_asset(self, row, asset_id):
        require(
            self.entitlements().rules()["voice_enabled"], "PRACTICE_VOICE_DISABLED", "语音作答暂未开放", 409
        )
        asset = owned(self.db, MediaAsset, asset_id, self.uid)
        require(
            asset.practice_session_id == row["id"]
            and asset.media_type == "PRACTICE_AUDIO"
            and asset.status == "READY"
            and aware(asset.expires_at) > utcnow(),
            "MEDIA_INVALID_ASSET",
            "录音不属于本次练习或已过期",
            409,
        )
        return asset

    @staticmethod
    def current(content, row, number):
        require(row["status"] == "IN_PROGRESS", "PRACTICE_INVALID_STATE", "本次练习已结束", 409)
        turns = content["rounds"]
        require(
            turns and turns[-1]["round_no"] == number and turns[-1]["answer"] is None,
            "PRACTICE_ROUND_CONFLICT",
            "当前作答轮次已更新，请刷新页面",
            409,
        )
        return turns[-1]

    def transcribe(self, sid, data, key):
        row = self.repo.owned_session(self.db, sid, self.uid, lock=True)

        def recognize():
            content = self.decrypt_json(row["content_encrypted"])
            self.current(content, row, data.round_no)
            IdentityService(self.rt, self.db, self.uid).require_consents(
                "PRIVACY", "TERMS", "AI_PROCESSING", "MICROPHONE"
            )
            asset = self.audio_asset(row, data.asset_id)
            cached = content.setdefault("transcripts", {}).get(asset.id)
            if cached:
                return cached
            result = self.rt.ai(
                self.db,
                self.uid,
                "asr",
                {
                    "file_url": self.rt.storage.url(asset),
                    "object_key": asset.object_key,
                    "mime_type": asset.mime_type,
                    "language": "zh-CN",
                    "duration_ms": asset.duration_ms,
                },
                Transcript,
                request_id=self.rid,
            )
            require(
                result["text"].strip(), "PRACTICE_ASR_EMPTY", "未识别到清晰语音，请重录或改用文字作答", 422
            )
            content["transcripts"][asset.id] = result
            self.db.execute(
                self.repo.table("question_practice_sessions")
                .update()
                .where(self.repo.table("question_practice_sessions").c.id == sid)
                .values(content_encrypted=self.encrypt_json(content), updated_at=utcnow())
            )
            return result

        return self.idem(f"practice:asr:{sid}", key, data.model_dump(), recognize)

    def ai(self, operation, payload, schema, validate=None):
        return self.rt.ai(
            self.db, self.uid, operation, payload, schema, request_id=self.rid, validate=validate
        )

    def save_content(self, sid, content):
        table = self.repo.table("question_practice_sessions")
        self.db.execute(
            table.update()
            .where(table.c.id == sid)
            .values(content_encrypted=self.encrypt_json(content), updated_at=utcnow())
        )

    def complete(self, row, content):
        require(any(turn.get("answer") for turn in content["rounds"]), "PRACTICE_NO_ANSWER", "请至少回答一轮后再结束", 409)
        if row["status"] == "FINISHING" and row.get("report_task_id"):
            return
        state = SimpleNamespace(status=row["status"])
        transition(state, "FINISHING")
        task = self.task(self.report_event, row["id"])
        table = self.repo.table("question_practice_sessions")
        self.db.execute(table.update().where(table.c.id == row["id"]).values(status=state.status,
            report_task_id=task.id, content_encrypted=self.encrypt_json(content), updated_at=utcnow()))
        self.audit("PRACTICE_REPORT_QUEUED", row["id"])

    def generate_report(self, sid, task_id):
        # The outbox task lock serializes workers. Keep the session readable and
        # allow experience ratings while the remote model is generating its review.
        row = self.repo.owned_session(self.db, sid, self.uid)
        if row["status"] == "CANCELLED" or row.get("report_task_id") != task_id:
            return {"ignored": True}
        if row["status"] == "COMPLETED":
            return {"session_id": sid, "status": "COMPLETED"}
        require(row["status"] == "FINISHING", "PRACTICE_INVALID_STATE", "复盘任务状态已改变", 409)
        IdentityService(self.rt, self.db, self.uid).require_consents("PRIVACY", "TERMS", "AI_PROCESSING")
        content = self.decrypt_json(row["content_encrypted"])
        turns = [turn for turn in content["rounds"] if turn.get("answer")]
        require(turns, "PRACTICE_NO_ANSWER", "请至少回答一轮后再结束", 409)
        state = SimpleNamespace(status=row["status"])
        substantive = any(len(turn["answer"].strip()) >= 20 for turn in turns)

        def validate(report):
            for dimension in report["dimensions"]:
                evidence = dimension["evidence"]
                require(
                    all(
                        quote.strip() and any(quote in turn["answer"] for turn in turns) for quote in evidence
                    ),
                    "AI_OUTPUT_INVALID",
                    "评分引用必须来自本次回答原文",
                    502,
                )
                if substantive and self.rt.settings.provider_mode != "mock":
                    require(dimension["score"] is not None, "AI_OUTPUT_INVALID",
                            "有实质回答时应对六维覆盖程度评分，内容不足计入扣分而非遗漏维度", 502)
                require(
                    dimension["score"] is None or evidence,
                    "AI_OUTPUT_INVALID",
                    "有分数的维度必须提供回答证据",
                    502,
                )
                require(
                    dimension["score"] is not None or (not evidence and "无法判断" in dimension["feedback"]),
                    "AI_OUTPUT_INVALID",
                    "无法评分的维度需说明缺失信息且不得附带评分证据",
                    502,
                )

        report = self.ai(
            "practice_report",
            {
                "question": content["question"]["question_text"],
                "turns": [{"turn_id": f"R{turn['round_no']}", "question": turn["question"], "answer": turn["answer"]} for turn in turns],
                "require_all_dimension_scores": substantive,
                "scoring_scope": "只评本题回答的覆盖程度，不推断用户真实能力；未覆盖的实现、实践及权衡应低分并说明缺口",
                "config": {"language": "zh-CN"},
            },
            PracticeReport,
            validate,
        )
        scores = [d["score"] for d in report["dimensions"] if d["score"] is not None]
        report["overall_score"] = round(sum(scores) / len(scores), 1) if scores else None
        report["disclaimer"] = AI_TRAINING_DISCLAIMER
        report["evaluation_version"] = "2.0"
        report["is_mock"] = self.rt.settings.provider_mode == "mock"
        transition(state, "COMPLETED")
        table = self.repo.table("question_practice_sessions")
        saved = self.db.execute(
            table.update()
            .where(table.c.id == row["id"], table.c.user_id == self.uid,
                   table.c.status == "FINISHING", table.c.report_task_id == task_id)
            .values(
                status=state.status,
                content_encrypted=self.encrypt_json(content),
                report_encrypted=self.encrypt_json(report),
                completed_at=utcnow(),
                updated_at=utcnow(),
            )
        )
        if not saved.rowcount:
            return {"ignored": True}
        self.audit("QUESTION_PRACTICE_COMPLETED", row["id"])
        return {"session_id": sid, "status": "COMPLETED"}

    def mark_report_failed(self, sid, task_id):
        row = self.repo.owned_session(self.db, sid, self.uid, lock=True)
        if row["status"] == "FINISHING" and row.get("report_task_id") == task_id:
            state = SimpleNamespace(status=row["status"])
            transition(state, "REPORT_FAILED")
            table = self.repo.table("question_practice_sessions")
            self.db.execute(table.update().where(table.c.id == sid).values(status=state.status, updated_at=utcnow()))

    def retry_report(self, sid, key):
        from app.workers.processor import retry_task

        row = self.repo.owned_session(self.db, sid, self.uid, lock=True)
        def retry():
            if row["status"] == "REPORT_FAILED":
                task = owned(self.db, Task, row["report_task_id"], self.uid)
                retry_task(self.rt, self.db, task, self.uid)
            return self.view(self.repo.owned_session(self.db, sid, self.uid))
        return self.idem(f"practice:report-retry:{sid}", key, {}, retry)

    def regenerate_report(self, sid, key):
        row = self.repo.owned_session(self.db, sid, self.uid, lock=True)
        def regenerate():
            require(row["status"] in ("COMPLETED", "FINISHING"), "PRACTICE_INVALID_STATE", "当前复盘不可重新生成", 409)
            if row["status"] == "COMPLETED":
                IdentityService(self.rt, self.db, self.uid).require_consents("PRIVACY", "TERMS", "AI_PROCESSING")
                self.complete(row, self.decrypt_json(row["content_encrypted"]))
            return self.view(self.repo.owned_session(self.db, sid, self.uid))
        return self.idem(f"practice:report-regenerate:{sid}", key, {}, regenerate)

    def answer(self, sid, data, key):
        row = self.repo.owned_session(self.db, sid, self.uid, lock=True)

        def submit():
            IdentityService(self.rt, self.db, self.uid).require_consents("PRIVACY", "TERMS", "AI_PROCESSING")
            content = self.decrypt_json(row["content_encrypted"])
            current = self.current(content, row, data.round_no)
            if data.mode == "VOICE":
                self.audio_asset(row, data.asset_id)
            current.update(answer=data.text, mode=data.mode, asset_id=data.asset_id)
            if data.end_session or len(content["rounds"]) >= row["max_rounds"]:
                self.complete(row, content)
            else:

                def validate(result):
                    require(
                        result["answer_evidence"] in data.text,
                        "AI_OUTPUT_INVALID",
                        "追问依据必须来自本轮回答",
                        502,
                    )
                    require(
                        result["question"] not in [turn["question"] for turn in content["rounds"]],
                        "AI_OUTPUT_INVALID",
                        "追问不能重复已经问过的问题",
                        502,
                    )

                next_question = self.ai(
                    "practice_followup",
                    {
                        "question": content["question"]["question_text"],
                        "turns": content["rounds"],
                        "next_round": len(content["rounds"]) + 1,
                        "max_rounds": row["max_rounds"],
                        "config": {"language": "zh-CN"},
                    },
                    PracticeFollowup,
                    validate,
                )
                content["rounds"].append(
                    {
                        "round_no": len(content["rounds"]) + 1,
                        "question": next_question["question"],
                        "answer": None,
                        "answer_evidence": next_question["answer_evidence"],
                    }
                )
                self.save_content(sid, content)
            self.audit("QUESTION_PRACTICE_ANSWERED", sid)
            return self.view(self.repo.owned_session(self.db, sid, self.uid))

        return self.idem(f"practice:answer:{sid}", key, data.model_dump(), submit)

    def finish(self, sid, key):
        row = self.repo.owned_session(self.db, sid, self.uid, lock=True)

        def finish_once():
            if row["status"] != "COMPLETED":
                IdentityService(self.rt, self.db, self.uid).require_consents(
                    "PRIVACY", "TERMS", "AI_PROCESSING"
                )
                self.complete(row, self.decrypt_json(row["content_encrypted"]))
            return self.view(self.repo.owned_session(self.db, sid, self.uid))

        return self.idem(f"practice:finish:{sid}", key, {}, finish_once)
