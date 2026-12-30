from datetime import timedelta

from sqlalchemy import select

from app.core.errors import BusinessError, require
from app.core.security import new_id, utcnow
from app.core.state import transition
from app.db.interview_repository import question_history
from app.db.models import InterviewPlan, JobProfile, MediaAsset, ResumeAsset, Turn
from app.modules.identity.service import IdentityService
from app.modules.interview.diversity import (
    balance_slot,
    experience_slot,
    fresh_grounded,
    repeated,
    require_fresh,
    rotate_bank,
)
from app.modules.interview.pacing import time_budget
from app.modules.interview.planner import (
    VERSION,
    annotate_plan,
    build_blueprint,
    eligible_bank,
    planning_slots,
    skills_in,
    validate_question,
)
from app.modules.interview.service import InterviewService
from app.modules.job_profile.resume_facts import recent_employment, resume_facts
from app.modules.shared import Service
from app.providers.ai import decode_audio
from app.providers.live import audio_turn, live_sink, publish
from app.schemas.contracts import Decision, GeneratedPlan, Question, SynthesizedAudio, Transcript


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

    def career_context(self, row, overview=""):
        resume = self.db.get(ResumeAsset, row.resume_asset_id) if row.resume_asset_id else None
        raw = self.rt.security.decrypt(resume.text_encrypted) if resume and resume.text_encrypted else ""
        # Reindex existing resumes too, without rewriting their encrypted source.
        structure = (
            resume_facts(raw) if raw else self.decrypt_json(resume.summary_encrypted, {}) if resume else {}
        )
        employers = recent_employment(structure)
        recent_names = {item["company"] for item in employers}
        return {
            "resume": structure,
            "recent_employers": employers,
            "excluded_employers": [item["company"] for item in structure.get("employment_history", [])
                                   if item["company"] not in recent_names],
            "resume_excerpt": raw,
            "career_overview": overview,
            "employment_focus": "优先最近一两段真实经历，技术与JD相关；未知事实先确认，不编造。",
        }

    def diversity(self, row):
        if not hasattr(self, "_question_histories"):
            self._question_histories = {}
        if row.id not in self._question_histories:
            job = self.db.get(JobProfile, row.job_profile_id)
            encrypted, count = question_history(self.db, self.uid, row.id, job.job_title)
            stored = self.db.scalar(select(InterviewPlan).where(InterviewPlan.interview_id == row.id))
            saved = self.decrypt_json(stored.plan_encrypted, {}) if stored else {}
            self._question_histories[row.id] = {
                "previous_questions": [self.rt.security.decrypt(text) for text in encrypted],
                "variation": saved.get("diversity_policy", {}).get("variation")
                or {"sequence": count, "session_id": row.id},
            }
        return self._question_histories[row.id]

    def blueprint(self, row, career):
        job = self.db.get(JobProfile, row.job_profile_id)
        return build_blueprint(
            career,
            job.job_title,
            self.rt.security.decrypt(job.jd_encrypted),
            self.decrypt_json(job.profile_encrypted),
            job.seniority,
            row.config_json,
            variation=self.diversity(row)["variation"],
        )

    def bank_choice(self, items, slot, blueprint, previous):
        for item in items:
            if not eligible_bank(item, slot, blueprint):
                continue
            try:
                question = validate_question(
                    self._bank_question(item, slot["jd_evidence"]), slot, blueprint, previous
                )
                require_fresh(question["text"], previous)
                question = Question.model_validate(question).model_dump()
            except (BusinessError, ValueError):
                continue
            return question, {
                "item_id": item["id"],
                "source_id": item["source_id"],
                "attribution": item["attribution"],
                "match_reason": "仅补充规划中的JD或专业题；技术有依据且不假设个人经历",
            }
        return None, None

    def prepare(self, row):
        if row.status != "PREPARING":
            return {"status": row.status}
        IdentityService(self.rt, self.db, self.uid).require_consents("PRIVACY", "TERMS", "AI_PROCESSING")
        job = self.db.get(JobProfile, row.job_profile_id)
        jd = self.rt.security.decrypt(job.jd_encrypted)
        career = self.career_context(row)
        blueprint = self.blueprint(row, career)
        slots = planning_slots(blueprint, row.config_json["question_count"])
        repairs = []
        history = self.diversity(row)["previous_questions"]

        def validate(plan):
            require(len(plan["questions"]) == len(slots), "AI_OUTPUT_INVALID", "面试计划题数不符", 502)
            previous = list(history)
            repairs.clear()
            for index, question in enumerate(plan["questions"]):
                slot = slots[index]
                try:
                    question = validate_question(question, slot, blueprint, previous)
                    require_fresh(question["text"], previous)
                except BusinessError as error:
                    # Repair a bad slot, rather than repeatedly regenerating all valid questions.
                    question, selection = self.bank_choice(bank_items, slot, blueprint, previous)
                    if not question:
                        candidate = fresh_grounded(slot, {"config": row.config_json, "job_title": job.job_title}, blueprint, previous)
                        question = Question.model_validate(candidate).model_dump()
                    repairs.append({"sequence": index + 1, "reason_code": error.code,
                                    "source": "question_bank" if selection else "grounded_template"})
                plan["questions"][index] = question
                previous.append(question["text"])

        from app.modules.question_bank import QuestionBankService

        bank_items = QuestionBankService(self.db, self.rt.settings.github_token).match(
            job.job_title,
            self.decrypt_json(job.profile_encrypted),
            career,
            row.config_json["language"],
            previous=history,
            limit=min(80, max(30, row.config_json["question_count"] * 5)),
            seniority=job.seniority,
            difficulty=row.config_json["difficulty"],
        )
        bank_items = rotate_bank(bank_items, row.id)
        plan = self.rt.ai(
            self.db,
            self.uid,
            "plan",
            {
                "job_title": job.job_title,
                "target_position": job.job_title,
                "seniority": job.seniority,
                "jd_text": jd,
                "job_profile": self.decrypt_json(job.profile_encrypted),
                **career,
                "resume_excerpt": career["resume_excerpt"][:16000],
                "planning_slots": slots,
                "question_variation": self.diversity(row)["variation"],
                "avoid_previous_questions": [text[:600] for text in history[:40]],
                "diversity_policy": "在当前简历事实和JD范围内更换问题切入点、技术子主题和场景约束；不得只换措辞复用历史题目。工作经历只聚焦最近两家公司，经历题含追问控制在50%以内。",
                "planning_weights": blueprint["base_weights"],
                "weights_usage": "question_allocation_only_not_scoring",
                "licensed_question_examples": [
                    {
                        "question": item["question_text"],
                        "tags": item["knowledge_points_json"],
                        "source_attribution": item["attribution"],
                    }
                    for item in bank_items[:12]
                ],
                "question_bank_policy": "题库仅作JD/技术参考，不得覆盖最近公司经历题，不将公开面经公司标签当作候选人雇主。",
                "config": row.config_json,
                "time_budget": time_budget(row.config_json, 0),
            },
            GeneratedPlan,
            row.id,
            request_id=self.rid,
            validate=validate,
        )
        selections = {}
        used = set()
        for index, slot in enumerate(slots):
            others = history + [q["text"] for position, q in enumerate(plan["questions"]) if position != index]
            question, selection = self.bank_choice(
                [item for item in bank_items if item["id"] not in used], slot, blueprint, others
            )
            if question:
                plan["questions"][index] = question
                selections[str(index)] = selection
                used.add(selection["item_id"])
        plan["diversity_policy"] = {"history_question_count": len(history), "variation": self.diversity(row)["variation"], "experience_max_ratio": 0.5}
        plan["bank_selections"] = selections
        annotate_plan(plan, blueprint)
        plan["planning_policy"]["generation_repairs"] = repairs
        self.db.add(
            InterviewPlan(
                interview_id=row.id,
                plan_encrypted=self.encrypt_json(plan),
                model_name=self.rt.model_name,
                prompt_version=VERSION,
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
            except BusinessError as exc:
                if not live_sink.get() or exc.code not in ("AI_PROVIDER_BUSY", "AI_CIRCUIT_OPEN", "AI_OUTPUT_INVALID", "AI_PROVIDER_REJECTED"):
                    raise
                output = {"audio_base64": "", "mime_type": "audio/wav"}
                publish("audio_reset", turn_id=turn.id)
                publish("notice", turn_id=turn.id, code="REALTIME_TTS_UNAVAILABLE", text="本题语音暂不可用，您可阅读题目后直接回答。")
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
            require(len(text) <= 100000, "AI_OUTPUT_INVALID", "回答转写超过限制", 502)
            turn.transcript_encrypted = self.rt.security.encrypt(text)
            confidence_values = [t["confidence"] for t in transcripts if t["confidence"] is not None]
            turn.confidence = min(confidence_values) if confidence_values else None
            from app.runtime import checkpoint_buffer

            checkpoints = checkpoint_buffer.get()
            if checkpoints is not None:
                checkpoints.append((turn.id, turn.transcript_encrypted, turn.confidence))
        publish("transcript", turn_id=turn.id, text=self.rt.security.decrypt(turn.transcript_encrypted))
        publish("thinking", turn_id=turn.id)
        return self.decide(row, turn, end_session=bool((payload or {}).get("end_session")), skip_question=bool((payload or {}).get("skip_question")))

    def transcribe(self, row, turn, asset_id):
        asset = self.db.get(MediaAsset, asset_id)
        from app.modules.media.service import aware

        require(
            asset and asset.status == "READY" and aware(asset.expires_at) > utcnow(),
            "MEDIA_INVALID_ASSET",
            "回答媒体已删除或过期",
            409,
        )
        from app.modules.interview.transcription import verified_transcript

        live_text = verified_transcript(self.rt, self.uid, turn.id, None, asset)
        if live_text:
            return {"text": live_text, "confidence": None, "language": row.config_json["language"],
                    "duration_ms": asset.duration_ms}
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

    def decide(self, row, turn, end_session=False, skip_question=False):
        text = self.rt.security.decrypt(turn.transcript_encrypted)
        cursor, parts = turn, [text]
        for _ in range(4):
            if cursor.turn_type != "SUPPLEMENT" or not cursor.parent_turn_id:
                break
            parent = self.db.get(Turn, cursor.parent_turn_id)
            if not parent or parent.interview_id != row.id or not parent.transcript_encrypted:
                break
            parts.insert(0, self.rt.security.decrypt(parent.transcript_encrypted))
            cursor = parent
        text = "\n".join(parts)[-20000:]
        orchestration = InterviewService(self.rt, self.db, self.uid, self.rid)
        turns = orchestration.turns(row)
        same_main = [t for t in turns if t.main_index == turn.main_index]
        follow_count = sum(t.turn_type == "FOLLOW_UP" for t in same_main)
        clarify_count = sum(t.turn_type == "CLARIFICATION" for t in same_main)
        config = row.config_json
        from app.modules.interview.policy import InterviewPolicyEngine
        from app.modules.interview.predictor import FollowupPredictor

        policy = InterviewPolicyEngine(config, follow_count, clarify_count, [
            {"question": self.rt.security.decrypt(t.question_encrypted),
             "answer": self.rt.security.decrypt(t.transcript_encrypted) if t.transcript_encrypted else ""}
            for t in turns if t.status == "COMPLETED" or t.id == turn.id
        ])
        preview = FollowupPredictor(self.rt, self.db, self.uid).snapshot(turn.id, text)
        stored_plan = self.db.scalar(select(InterviewPlan).where(InterviewPlan.interview_id == row.id))
        plan_content = self.decrypt_json(stored_plan.plan_encrypted, {}) if stored_plan else {}
        planned_questions = plan_content.get("questions", [])
        active_plan = planned_questions[turn.main_index] if turn.main_index < len(planned_questions) else {}
        overview = (
            self.rt.security.decrypt(turns[0].transcript_encrypted)
            if turns and turns[0].transcript_encrypted
            else ""
        )
        career = self.career_context(row, overview)
        low_quality = not text.strip() or (turn.confidence is not None and turn.confidence < 0.6)
        budget = time_budget(config, orchestration.elapsed(row))
        decision_fallback = False
        if end_session or not budget["can_ask"]:
            decision = {
                "action": "FINISH",
                "question": None,
                "reason": "用户主动结束或剩余时间不足以完成下一轮",
                "answer_summary": text[:2000],
            }
        elif skip_question:
            decision = {"action": "NEXT_QUESTION", "question": None, "reason": "用户主动跳过本题",
                        "answer_summary": text[:160]}
        elif low_quality:
            decision = {
                "action": "CLARIFY",
                "question": "未能清楚识别刚才的回答，请重新说明或改用文字回答。",
                "reason": "ASR 置信度不足，此轮不计入能力评分",
                "answer_summary": "",
            }
        else:
            job = self.db.get(JobProfile, row.job_profile_id)

            history = self.diversity(row)["previous_questions"]

            def validate_decision(result):
                if result["action"] != "FOLLOW_UP" or not result.get("question"):
                    return
                if (repeated(result["question"], history + [self.rt.security.decrypt(t.question_encrypted) for t in turns])
                        or any(company in result["question"] for company in career["excluded_employers"])):
                    result.update(action="NEXT_QUESTION", question=None, reason="避免重复提问或回溯更早公司经历")
                    return
                allowed = set(
                    skills_in(
                        career["resume_excerpt"]
                        + "\n"
                        + career["career_overview"]
                        + "\n"
                        + text
                        + "\n"
                        + self.rt.security.decrypt(job.jd_encrypted)
                    )
                )
                require(
                    not (set(skills_in(result["question"])) - allowed),
                    "AI_OUTPUT_INVALID",
                    "追问不得引入无依据的技术经历",
                    502,
                )

            try:
                decision = self.rt.ai(
                    self.db,
                    self.uid,
                    "decision",
                    {
                        "job_profile": self.decrypt_json(job.profile_encrypted),
                        "config": config,
                        **career,
                        "resume_excerpt": career["resume_excerpt"][:16000],
                        "job_title": job.job_title,
                        "jd_text": self.rt.security.decrypt(job.jd_encrypted),
                        "seniority": job.seniority,
                        "current_question_plan": active_plan,
                        "avoid_previous_questions": [q[:600] for q in history[:20]],
                        "experience_policy": "只针对最近一至两家公司追问；经历题含追问最多50%，其余切换到JD相关能力与场景，避免重复历史题。",
                        "time_budget": budget,
                        "question": self.rt.security.decrypt(turn.question_encrypted),
                        "answer": text,
                        "follow_up_count": follow_count,
                        "interview_policy": policy.context(),
                        "speculative_directions": preview["content"] if preview else None,
                        "speculative_policy": "仅作为待核实方向；必须结合最终回答确认该点仍未覆盖，不直接采用预测结果，不重复已解答内容。",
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
                    validate=validate_decision,
                )
            except BusinessError as exc:
                if not live_sink.get() or exc.code not in ("AI_PROVIDER_BUSY", "AI_CIRCUIT_OPEN", "AI_OUTPUT_INVALID"):
                    raise
                decision_fallback = True
                decision = {
                    "action": "FOLLOW_UP", "question": "针对刚才的问题，请补充一个具体例子或验证结果。" if config["language"] != "en-US" else "Could you add one concrete example or validation result for the previous question?",
                    "reason": "实时模型暂不可用，使用保底追问；不据此生成评分或能力结论", "answer_summary": text[:160],
                }
                publish("notice", turn_id=turn.id, code="REALTIME_FALLBACK", text="模型响应暂时较慢，面试将使用备用提问继续。")
        asked_slots = [planned_questions[t.main_index] if t.main_index < len(planned_questions) else {}
                       for t in turns if t.turn_type in ("QUESTION", "FOLLOW_UP")]
        if (decision["action"] == "FOLLOW_UP" and experience_slot(active_plan)
                and (sum(experience_slot(q) for q in asked_slots) + 1) * 2 > len(asked_slots) + 1):
            decision = {**decision, "action": "NEXT_QUESTION", "question": None,
                        "reason": "经历类问题达到50%上限，切换岗位能力主题"}
        decision = policy.enforce(decision)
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
            plan = stored_plan
            bank = plan_content
            index = turn.main_index + 1
            blueprint = self.blueprint(row, career)
            slot = balance_slot(planning_slots(blueprint, index + 1)[index], blueprint, asked_slots)
            planned = bank["questions"][index] if index < len(bank["questions"]) else None
            # Answers to the opening chronology question can change the focus of
            # later questions. Replan each stale slot before it is asked.
            if not planned or (
                bank.get("planning_policy") and planned.get("planner_slot_id") != slot["planner_slot_id"]
            ):
                job = self.db.get(JobProfile, row.job_profile_id)
                previous = self.diversity(row)["previous_questions"] + [self.rt.security.decrypt(t.question_encrypted) for t in turns]

                def validate(question):
                    normalized = validate_question(question, slot, blueprint, previous)
                    require_fresh(normalized["text"], previous)
                    question.update(normalized)

                from app.modules.question_bank import QuestionBankService

                candidates = QuestionBankService(self.db, self.rt.settings.github_token).match(
                    job.job_title,
                    self.decrypt_json(job.profile_encrypted),
                    career,
                    config["language"],
                    previous=previous,
                    limit=40,
                    seniority=job.seniority,
                    difficulty=config["difficulty"],
                )
                candidates = rotate_bank(candidates, row.id)
                used = {item["item_id"] for item in bank.get("bank_selections", {}).values()}
                question, selection = self.bank_choice(
                    [item for item in candidates if item["id"] not in used], slot, blueprint, previous
                )
                if question:
                    bank.setdefault("bank_selections", {})[str(index)] = selection
                else:
                    try:
                        if decision_fallback:
                            raise BusinessError("AI_PROVIDER_BUSY", "使用已验证的保底题目", 503)
                        question = self.rt.ai(
                            self.db,
                            self.uid,
                            "question",
                            {
                                "job_title": job.job_title,
                                "seniority": job.seniority,
                                "jd_text": self.rt.security.decrypt(job.jd_encrypted),
                                "job_profile": self.decrypt_json(job.profile_encrypted),
                                "config": config,
                                **career,
                                "resume_excerpt": career["resume_excerpt"][:16000],
                                "planning_slot": slot,
                                "time_budget": time_budget(config, orchestration.elapsed(row)),
                                "question_number": index + 1,
                                "previous_questions": [q[:600] for q in previous[:50]],
                                "question_variation": self.diversity(row)["variation"],
                                "recent_answers": [
                                    self.rt.security.decrypt(t.transcript_encrypted)
                                    for t in turns[-4:]
                                    if t.transcript_encrypted
                                ],
                            },
                            Question,
                            row.id,
                            turn.id,
                            self.rid,
                            validate=validate,
                        )
                    except BusinessError as exc:
                        if exc.code not in ("AI_PROVIDER_BUSY", "AI_CIRCUIT_OPEN", "AI_OUTPUT_INVALID"):
                            raise
                        candidate = fresh_grounded(slot, {"config": config, "job_title": job.job_title}, blueprint, previous)
                        question = Question.model_validate(candidate).model_dump()
                        publish("notice", turn_id=turn.id, code="REALTIME_FALLBACK", text="模型响应暂时较慢，面试将使用已校验的备用题目继续。")
                if index >= len(bank["questions"]):
                    bank["questions"].append(question)
                else:
                    bank["questions"][index] = question
                    if not selection:
                        bank.get("bank_selections", {}).pop(str(index), None)
                annotate_plan(bank, blueprint)
                plan.plan_encrypted = self.encrypt_json(bank)
            else:
                question = planned
            if time_budget(config, orchestration.elapsed(row))["can_ask"]:
                self.new_turn(row, question, index)
            else:
                decision["action"] = "FINISH"
                orchestration.schedule_report(row)
        turn.decision_encrypted = self.encrypt_json(decision)
        return {"decision": decision, "status": row.status, "current_turn_no": row.current_turn_no}
