from datetime import timedelta

from sqlalchemy import select

from app.core.errors import require
from app.core.security import new_id, utcnow
from app.core.state import transition
from app.db.models import InterviewPlan, JobProfile, MediaAsset, ResumeAsset, Turn
from app.modules.identity.service import IdentityService
from app.modules.interview.pacing import time_budget
from app.modules.interview.service import InterviewService
from app.modules.job_profile.resume_facts import recent_employment
from app.modules.shared import Service
from app.providers.ai import decode_audio
from app.providers.live import audio_turn, live_sink, publish
from app.schemas.contracts import Decision, Plan, Question, SynthesizedAudio, Transcript


class EngineService(Service):
    @staticmethod
    def _bank_question(item, jd):
        evidence = next((part.strip() for part in jd.splitlines() if part.strip()), jd[:1000])[:1000]
        question_text = item["question_text"]
        if item["attribution_required"]:
            from urllib.parse import urlparse

            source = urlparse(item["source_url"]).hostname or item["source_url"]
            question_text += f"\n\n（题目来源：{item['attribution']} · {source}）"
        return {
            "text": question_text,
            "competency": item["assessment_objective"]
            or ", ".join(item["knowledge_points_json"] or [])
            or item["question_type"],
            "question_type": item["question_type"],
            "jd_evidence": evidence,
        }

    def career_context(self, row):
        resume = self.db.get(ResumeAsset, row.resume_asset_id) if row.resume_asset_id else None
        structure = self.decrypt_json(resume.summary_encrypted, {}) if resume else {}
        return {
            "resume": structure,
            "recent_employers": recent_employment(structure),
            "resume_excerpt": self.rt.security.decrypt(resume.text_encrypted)[:16000]
            if resume and resume.text_encrypted
            else "",
            "employment_focus": "优先围绕最近两家公司的职责、项目、个人贡献和技术权衡；无法确认时先询问，不编造任职经历。",
        }

    def prepare(self, row):
        if row.status != "PREPARING":
            return {"status": row.status}
        IdentityService(self.rt, self.db, self.uid).require_consents("PRIVACY", "TERMS", "AI_PROCESSING")
        job = self.db.get(JobProfile, row.job_profile_id)
        jd = self.rt.security.decrypt(job.jd_encrypted)

        def validate(plan):
            require(
                len(plan["questions"]) == row.config_json["question_count"],
                "AI_OUTPUT_INVALID",
                "面试计划题数不符",
                502,
            )
            require(
                all(q["jd_evidence"] in jd for q in plan["questions"]),
                "AI_OUTPUT_INVALID",
                "问题未提供真实 JD 证据",
                502,
            )
            require(
                len({q["text"] for q in plan["questions"]}) == len(plan["questions"]),
                "AI_OUTPUT_INVALID",
                "面试计划包含重复问题",
                502,
            )

        career = self.career_context(row)
        job_profile = self.decrypt_json(job.profile_encrypted)
        from app.modules.question_bank import QuestionBankService, hash_text

        bank_items = QuestionBankService(self.db, self.rt.settings.github_token).match(
            job.job_title,
            job_profile,
            career,
            row.config_json["language"],
            limit=row.config_json["question_count"],
            seniority=job.seniority,
            difficulty=row.config_json["difficulty"],
        )
        plan = self.rt.ai(
            self.db,
            self.uid,
            "plan",
            {
                "job_title": job.job_title,
                "jd_text": jd,
                "job_profile": self.decrypt_json(job.profile_encrypted),
                **career,
                "licensed_question_examples": [
                    {
                        "question": item["question_text"],
                        "tags": item["knowledge_points_json"],
                        "public_interview_company_associations": item["company_labels_json"],
                        "source_attribution": item["attribution"],
                    }
                    for item in bank_items[:12]
                ],
                "company_label_policy": "公司标签表示公开面经关联，不代表企业官方题目或官方确认。",
                "config": row.config_json,
                "time_budget": time_budget(row.config_json, 0),
            },
            Plan,
            row.id,
            request_id=self.rid,
            validate=validate,
        )
        # Establish chronology before drilling into projects, including sessions with no resume.
        companies = [item["company"] for item in self.career_context(row)["recent_employers"]]
        if row.config_json["language"] == "en-US":
            intro = f"For the {job.job_title} role, please introduce your experience at your two most recent employers{(' (' + ', '.join(companies) + ')') if companies else ''}, including dates, responsibilities and a representative project. If you have no employment history, describe an internship or relevant project."
        else:
            intro = f"针对{job.job_title}岗位，请{'结合简历，' if row.resume_asset_id else ''}简要介绍您最近两家公司的就职时间、主要职责及代表性项目{('（' + '、'.join(companies) + '）') if companies else ''}。若尚无工作经历，可以介绍实习或相关项目。"
        plan["questions"][0]["text"] = intro
        selections = {}
        planned_hashes = {hash_text(item["text"]) for item in plan["questions"]}
        bank_items = [item for item in bank_items if hash_text(item["question_text"]) not in planned_hashes]
        for index, item in enumerate(bank_items[: max(0, len(plan["questions"]) - 1)], start=1):
            plan["questions"][index] = self._bank_question(item, jd)
            selections[str(index)] = {
                "item_id": item["id"],
                "source_id": item["source_id"],
                "attribution": item["attribution"],
                "match_reason": "岗位、技术栈及简历经历标签匹配",
            }
        plan["bank_selections"] = selections
        self.db.add(
            InterviewPlan(
                interview_id=row.id, plan_encrypted=self.encrypt_json(plan), model_name=self.rt.model_name
            )
        )
        self.new_turn(row, plan["questions"][0], 0)
        transition(row, "READY")
        row.failure_code = None
        return {"status": row.status}

    def new_turn(self, row, question, main_index, kind="QUESTION", parent=None):
        row.current_turn_no += 1
        turn = Turn(
            interview_id=row.id,
            turn_no=row.current_turn_no,
            main_index=main_index,
            competency=question["competency"],
            question_encrypted=self.rt.security.encrypt(question["text"]),
            turn_type=kind,
            parent_turn_id=parent,
        )
        self.db.add(turn)
        self.db.flush()
        if live_sink.get():
            self.rt.cache.put(
                f"live-turn:{self.uid}:{turn.id}", self.encrypt_json({"interview_id": row.id}), 120
            )
        publish(
            "question",
            turn_id=turn.id,
            text=question["text"],
            main_index=main_index,
            turn_no=turn.turn_no,
            turn_type=kind,
            competency=turn.competency,
        )
        if row.mode != "TEXT":
            token = audio_turn.set(turn.id)
            try:
                output = self.rt.ai(
                    self.db,
                    self.uid,
                    "tts",
                    {"text": question["text"], "language": row.config_json["language"]},
                    SynthesizedAudio,
                    row.id,
                    turn.id,
                    self.rid,
                )
            finally:
                audio_turn.reset(token)
            audio = decode_audio(output["audio_base64"])
            if audio:
                require(
                    len(audio) <= 10 * 1024 * 1024 and output.get("mime_type") in ("audio/mpeg", "audio/wav"),
                    "AI_OUTPUT_INVALID",
                    "TTS 音频格式或大小无效",
                    502,
                )
                asset_id = new_id()
                extension = "wav" if output["mime_type"] == "audio/wav" else "mp3"
                key = f"{self.rt.settings.environment}/users/{self.uid}/tts/{asset_id}.{extension}"
                if self.rt.settings.storage_backend == "oss":
                    key = f"ai-interview/user/{self.uid}/generated/{asset_id}.{extension}"
                self.rt.storage.put(key, audio, output["mime_type"])
                asset = MediaAsset(
                    id=asset_id,
                    user_id=self.uid,
                    interview_id=row.id,
                    turn_id=turn.id,
                    media_type="TTS",
                    object_key=key,
                    filename=f"{asset_id}.{extension}",
                    mime_type=output["mime_type"],
                    size_bytes=len(audio),
                    status="READY",
                    expires_at=utcnow() + timedelta(days=self.rt.settings.media_retention_days),
                )
                self.db.add(asset)
                self.db.flush()
                turn.question_asset_id = asset.id
        publish("audio_end", turn_id=turn.id)
        return turn

    def answer(self, row, turn, payload=None):
        if row.status not in ("IN_PROGRESS", "PAUSED") or turn.status == "COMPLETED":
            return {"status": row.status, "turn_id": turn.id}
        IdentityService(self.rt, self.db, self.uid).require_consents("PRIVACY", "TERMS", "AI_PROCESSING")
        if not turn.transcript_encrypted:
            publish("transcribing", turn_id=turn.id)
            asset_ids = (payload or {}).get("asset_ids") or [turn.answer_asset_id]
            transcripts = []
            for asset_id in asset_ids:
                transcripts.append(self.transcribe(row, turn, asset_id))
            text = "\n".join(t["text"] for t in transcripts)
            require(len(text) <= 20000, "AI_OUTPUT_INVALID", "回答转写超过限制", 502)
            turn.transcript_encrypted = self.rt.security.encrypt(text)
            confidence_values = [t["confidence"] for t in transcripts if t["confidence"] is not None]
            turn.confidence = min(confidence_values) if confidence_values else None
            from app.runtime import checkpoint_buffer

            checkpoints = checkpoint_buffer.get()
            if checkpoints is not None:
                checkpoints.append((turn.id, turn.transcript_encrypted, turn.confidence))
        publish("transcript", turn_id=turn.id, text=self.rt.security.decrypt(turn.transcript_encrypted))
        publish("thinking", turn_id=turn.id)
        return self.decide(row, turn, end_session=bool((payload or {}).get("end_session")))

    def transcribe(self, row, turn, asset_id):
        asset = self.db.get(MediaAsset, asset_id)
        from app.modules.media.service import aware

        require(
            asset and asset.status == "READY" and aware(asset.expires_at) > utcnow(),
            "MEDIA_INVALID_ASSET",
            "回答媒体已删除或过期",
            409,
        )
        transcript = self.rt.ai(
            self.db,
            self.uid,
            "asr",
            {
                "file_url": self.rt.storage.url(asset),
                "object_key": asset.object_key,
                "mime_type": asset.mime_type,
                "language": row.config_json["language"],
                "duration_ms": asset.duration_ms,
            },
            Transcript,
            row.id,
            turn.id,
            self.rid,
        )
        return transcript

    def decide(self, row, turn, end_session=False):
        text = self.rt.security.decrypt(turn.transcript_encrypted)
        orchestration = InterviewService(self.rt, self.db, self.uid, self.rid)
        turns = orchestration.turns(row)
        same_main = [t for t in turns if t.main_index == turn.main_index]
        follow_count = sum(t.turn_type == "FOLLOW_UP" for t in same_main)
        clarify_count = sum(t.turn_type == "CLARIFICATION" for t in same_main)
        config = row.config_json
        low_quality = not text.strip() or (turn.confidence is not None and turn.confidence < 0.6)
        budget = time_budget(config, orchestration.elapsed(row))
        if end_session or not budget["can_ask"]:
            decision = {
                "action": "FINISH",
                "question": None,
                "reason": "用户主动结束或剩余时间不足以完成下一轮",
                "answer_summary": text[:2000],
            }
        elif low_quality:
            decision = {
                "action": "CLARIFY",
                "question": "未能清楚识别刚才的回答，请重新说明或改用文字回答。",
                "reason": "ASR 置信度不足，此轮不计入能力评分",
                "answer_summary": "",
            }
        else:
            job = self.db.get(JobProfile, row.job_profile_id)
            decision = self.rt.ai(
                self.db,
                self.uid,
                "decision",
                {
                    "job_profile": self.decrypt_json(job.profile_encrypted),
                    "config": config,
                    **self.career_context(row),
                    "time_budget": budget,
                    "career_overview": self.rt.security.decrypt(turns[0].transcript_encrypted)
                    if turns and turns[0].transcript_encrypted
                    else "",
                    "question": self.rt.security.decrypt(turn.question_encrypted),
                    "answer": text,
                    "follow_up_count": follow_count,
                    "recent_turns": [
                        {
                            "question": self.rt.security.decrypt(t.question_encrypted),
                            "answer_summary": self.decrypt_json(t.decision_encrypted, {}).get(
                                "answer_summary", ""
                            ),
                        }
                        for t in turns
                        if t.status == "COMPLETED"
                    ][-6:],
                    "covered_competencies": list({t.competency for t in turns if t.status == "COMPLETED"}),
                },
                Decision,
                row.id,
                turn.id,
                self.rid,
            )
        if decision["action"] == "FOLLOW_UP" and (
            not config["allow_follow_up"] or follow_count >= config["max_follow_ups"]
        ):
            decision["action"] = "NEXT_QUESTION"
        if decision["action"] == "CLARIFY" and clarify_count >= config["max_clarifications"]:
            decision["action"] = "NEXT_QUESTION"
        # LLM cannot unilaterally terminate a session before server-side limits.
        if decision["action"] == "FINISH" and not end_session and budget["can_ask"]:
            decision["action"] = "NEXT_QUESTION"
        turn.decision_encrypted = self.encrypt_json(decision)
        turn.status = "COMPLETED"
        if end_session or not time_budget(config, orchestration.elapsed(row))["can_ask"]:
            decision["action"] = "FINISH"
        if decision["action"] in ("FOLLOW_UP", "CLARIFY"):
            require(decision.get("question"), "AI_OUTPUT_INVALID", "追问或澄清缺少问题", 502)
            self.new_turn(
                row,
                {"text": decision["question"], "competency": turn.competency},
                turn.main_index,
                "FOLLOW_UP" if decision["action"] == "FOLLOW_UP" else "CLARIFICATION",
                turn.id,
            )
        elif decision["action"] == "FINISH":
            decision["action"] = "FINISH"
            orchestration.schedule_report(row)
        else:
            plan = self.db.scalar(select(InterviewPlan).where(InterviewPlan.interview_id == row.id))
            bank = self.decrypt_json(plan.plan_encrypted)
            index = turn.main_index + 1
            if index >= len(bank["questions"]):
                job = self.db.get(JobProfile, row.job_profile_id)
                jd = self.rt.security.decrypt(job.jd_encrypted)
                previous = [self.rt.security.decrypt(t.question_encrypted) for t in turns]

                def validate(question):
                    require(
                        question["jd_evidence"] in jd and question["text"] not in previous,
                        "AI_OUTPUT_INVALID",
                        "补充问题必须引用岗位原文且不能重复",
                        502,
                    )

                career = self.career_context(row)
                career["experience_context"] = "\n".join(
                    self.rt.security.decrypt(t.transcript_encrypted)
                    for t in turns
                    if t.status == "COMPLETED" and t.transcript_encrypted
                )[-12000:]
                job_profile = self.decrypt_json(job.profile_encrypted)
                from app.modules.question_bank import QuestionBankService

                candidates = QuestionBankService(self.db, self.rt.settings.github_token).match(
                    job.job_title,
                    job_profile,
                    career,
                    config["language"],
                    previous=previous,
                    limit=1,
                    seniority=job.seniority,
                    difficulty=config["difficulty"],
                )
                if candidates:
                    question = self._bank_question(candidates[0], jd)
                    bank.setdefault("bank_selections", {})[str(index)] = {
                        "item_id": candidates[0]["id"],
                        "source_id": candidates[0]["source_id"],
                        "attribution": candidates[0]["attribution"],
                        "match_reason": "结合岗位、技术栈及简历经历动态匹配",
                    }
                else:
                    question = self.rt.ai(
                        self.db,
                        self.uid,
                        "question",
                        {
                            "job_title": job.job_title,
                            "jd_text": jd,
                            "job_profile": self.decrypt_json(job.profile_encrypted),
                            "config": config,
                            **career,
                            "time_budget": time_budget(config, orchestration.elapsed(row)),
                            "question_number": index + 1,
                            "previous_questions": previous,
                            "career_overview": self.rt.security.decrypt(turns[0].transcript_encrypted) or "",
                            "recent_answers": [
                                self.rt.security.decrypt(t.transcript_encrypted) for t in turns[-4:]
                            ],
                        },
                        Question,
                        row.id,
                        turn.id,
                        self.rid,
                        validate=validate,
                    )
                bank["questions"].append(question)
                plan.plan_encrypted = self.encrypt_json(bank)
            else:
                question = bank["questions"][index]
            if time_budget(config, orchestration.elapsed(row))["can_ask"]:
                self.new_turn(row, question, index)
            else:
                decision["action"] = "FINISH"
                orchestration.schedule_report(row)
        turn.decision_encrypted = self.encrypt_json(decision)
        return {"decision": decision, "status": row.status, "current_turn_no": row.current_turn_no}
