"""Live captions and a short-lived, audio-bound transcript proof for answer submission."""

import asyncio
import base64
import hashlib
import io
import json
import threading
import time
import wave
from contextlib import suppress

from fastapi import WebSocketDisconnect
from sqlalchemy import func, select
from websocket import WebSocketException, WebSocketTimeoutException

from app.core.errors import BusinessError, require
from app.core.media_limits import ASR_CHUNK_SECONDS, RECORDING_MAX_MS
from app.core.security import new_id, utcnow
from app.db.models import AICallLog, Turn, User
from app.modules.identity.service import IdentityService
from app.modules.interview.service import InterviewService
from app.providers import qwen_realtime

analysis_slots = threading.BoundedSemaphore(4)
transcription_slots = threading.BoundedSemaphore(16)


def verified_transcript(rt, uid, turn_id, proof_id, asset):
    if not proof_id:
        proof_id = rt.cache.get(f"live-asr-latest:{uid}:{turn_id}")
    if not proof_id:
        return None
    try:
        encrypted = rt.cache.get(f"live-asr:{uid}:{turn_id}:{proof_id}")
        if not encrypted:
            return None
        proof = json.loads(rt.security.decrypt(encrypted))
        with wave.open(io.BytesIO(rt.storage.read(asset.object_key)), "rb") as audio:
            if (audio.getnchannels(), audio.getsampwidth(), audio.getframerate()) != (1, 2, 16000):
                return None
            digest = hashlib.sha256(audio.readframes(audio.getnframes())).hexdigest()
        return proof["text"] if digest == proof["sha256"] else None
    except (ValueError, KeyError, OSError, wave.Error):
        return None


async def transcribe_socket(ws, interview_id, *, practice_scope=None):
    rt = ws.app.state.runtime
    await ws.accept()
    upstream = None
    reader = None
    uid, turn_id, language = None, None, None
    started, pcm_bytes = time.monotonic(), 0
    pcm_digest = hashlib.sha256()
    provider_bytes, provider_epoch = 0, 0
    completed, success = asyncio.Event(), False
    pieces = {}
    final_items = set()
    failure = []
    last_check = started
    initial_cost, daily_cost = 0, 0
    acquired = False
    protocol, revision = 1, 0
    supplement_to_turn_id = None
    analysis_task, analyzed_text, analysis_at = None, "", 0
    send_lock = asyncio.Lock()

    async def send_event(value):
        async with send_lock:
            await ws.send_json(value)

    def analyze(text, version):
        from app.modules.interview.turn_boundary import TurnBoundaryService
        from app.schemas.turn_boundary import TurnBoundaryInput

        if not analysis_slots.acquire(blocking=False):
            return None
        try:
            with rt.db.session() as db:
                verdict = TurnBoundaryService(rt, db, uid).check(
                    interview_id, turn_id,
                    TurnBoundaryInput(transcript=text[-6000:], silence_ms=0, revision=version, proactive=True,
                                      supplement_to_turn_id=supplement_to_turn_id),
                )
            return verdict
        except BusinessError:
            return None
        finally:
            analysis_slots.release()

    async def preview(text, version):
        from app.modules.interview.predictor import FollowupPredictor

        def work():
            if not analysis_slots.acquire(blocking=False):
                return
            try:
                with rt.db.session() as db:
                    FollowupPredictor(rt, db, uid).prepare(interview_id, turn_id, text[:6000], version)
            except BusinessError:
                pass
            finally:
                analysis_slots.release()

        if len(text) >= 40 and not supplement_to_turn_id:
            await asyncio.to_thread(work)

    async def analyze_current(text, version):
        try:
            verdict = await asyncio.to_thread(analyze, text, version)
            if version == revision and verdict:
                await send_event({"type": "boundary", "text": text, "turn_id": turn_id, **verdict})
            if version == revision:
                await preview(text, version)
        except asyncio.CancelledError:
            raise
        except Exception:
            # Speculation is optional; its failure must not close ASR or the mic.
            return

    def schedule_analysis(force=False):
        nonlocal analysis_task, analyzed_text, analysis_at
        if protocol < 2 or (analysis_task and not analysis_task.done()):
            return
        text = "".join(pieces.values()).strip()
        now = time.monotonic()
        if not text or (not force and (text == analyzed_text or now - analysis_at < 3)):
            return
        analyzed_text, analysis_at = text, now
        analysis_task = asyncio.create_task(analyze_current(text, revision))

    def authorize(token, requested_turn):
        if practice_scope:
            return practice_scope.authorize(token, requested_turn)
        with rt.db.session() as db:
            user, _ = IdentityService(rt, db).authenticate(token)
            require(user.status == "ACTIVE", "AUTH_UNAUTHORIZED", "账号不可用", 401)
            identity = IdentityService(rt, db, user.id)
            identity.require_consents("PRIVACY", "TERMS", "AI_PROCESSING", "MICROPHONE")
            svc = InterviewService(rt, db, user.id)
            row = svc.get(interview_id)
            turn = svc.current(row)
            provisional = rt.cache.get(f"live-turn:{user.id}:{requested_turn}")
            valid_provisional = (
                provisional and json.loads(rt.security.decrypt(provisional)).get("interview_id") == row.id
            )
            require(
                row.status == "IN_PROGRESS"
                and turn
                and ((turn.id == requested_turn and turn.status == "WAITING_ANSWER") or valid_provisional),
                "INTERVIEW_INVALID_STATE",
                "当前轮次不可采集字幕",
                409,
            )
            used = db.scalar(
                select(func.coalesce(func.sum(AICallLog.cost_microunits), 0)).where(
                    AICallLog.interview_id == row.id
                )
            )
            daily = db.scalar(
                select(func.coalesce(func.sum(AICallLog.cost_microunits), 0)).where(
                    AICallLog.created_at >= utcnow().replace(hour=0, minute=0, second=0, microsecond=0)
                )
            )
            require(
                used < rt.settings.provider_cost_limit_microunits
                and daily < rt.settings.global_daily_cost_limit_microunits,
                "AI_COST_LIMIT",
                "AI 成本预算已用完",
                403,
            )
            return user.id, requested_turn, row.config_json["language"], used, daily

    async def receive_provider(connection, epoch):
        nonlocal revision
        try:
            while True:
                try:
                    raw = await asyncio.to_thread(connection.recv)
                except WebSocketTimeoutException:
                    # Thinking can be longer than the transport's read timeout.
                    # Quiet time is not a lost connection or an ended answer.
                    continue
                require(
                    isinstance(raw, str) and len(raw) <= 200000, "AI_OUTPUT_INVALID", "实时转写响应无效", 502
                )
                event = json.loads(raw)
                kind = event.get("type", "")
                if kind == "session.updated":
                    await send_event({"type": "ready", "protocol": protocol})
                elif kind in ("error", "conversation.item.input_audio_transcription.failed"):
                    raise BusinessError("LIVE_ASR_UNAVAILABLE", "实时转写暂不可用，将使用回答后的转写", 503)
                elif kind in (
                    "conversation.item.input_audio_transcription.text",
                    "conversation.item.input_audio_transcription.completed",
                ):
                    item = str(epoch) + ":" + str(event.get("item_id", "current"))
                    text = (
                        event.get("transcript", "")
                        if kind.endswith("completed")
                        else event.get("text", "") + event.get("stash", "")
                    )
                    require(
                        isinstance(text, str) and len(text) <= 20000, "AI_OUTPUT_INVALID", "字幕长度无效", 502
                    )
                    pieces[item] = text
                    revision += 1
                    if kind.endswith("completed"):
                        final_items.add(item)
                    else:
                        final_items.discard(item)
                    combined = "".join(pieces.values())
                    require(len(combined) <= 100000, "AI_OUTPUT_INVALID", "字幕超过限制", 502)
                    await send_event(
                        {"type": "caption", "text": combined, "final": len(final_items) == len(pieces), "revision": revision}
                    )
                    if kind.endswith("completed") or len(combined) - len(analyzed_text) >= 48:
                        schedule_analysis()
                elif kind == "session.finished":
                    completed.set()
                    return
        except Exception:
            failure.append(True)
            completed.set()

    try:
        require(bool(qwen_realtime.endpoint(rt.settings)), "LIVE_ASR_UNAVAILABLE", "服务未配置实时转写", 503)
        first = await asyncio.wait_for(ws.receive_json(), timeout=5)
        token = first.get("token", "")
        requested_turn = first.get("turn_id", "")
        protocol = 2 if first.get("protocol") == 2 and not practice_scope else 1
        supplement_to_turn_id = first.get("supplement_to_turn_id")
        require(supplement_to_turn_id is None or (isinstance(supplement_to_turn_id, str) and len(supplement_to_turn_id) <= 36),
                "INVALID_REQUEST", "补充轮次格式无效")
        require(
            isinstance(token, str) and len(token) <= 8192 and isinstance(requested_turn, str),
            "AUTH_UNAUTHORIZED",
            "实时字幕认证无效",
            401,
        )
        uid, turn_id, language, initial_cost, daily_cost = await asyncio.to_thread(
            authorize, token, requested_turn
        )
        acquired = transcription_slots.acquire(blocking=False)
        require(acquired, "LIVE_ASR_BUSY", "实时语音连接已满，请稍后重试", 503)
        require(rt.cache.hit(f"live-asr-open:{uid}", 20), "RATE_LIMITED", "实时转写请求过于频繁", 429)
        require(
            not rt.cache.get("provider:cooldown") and rt.cache.hit("provider:requests:minute", 1000),
            "AI_CIRCUIT_OPEN",
            "语音服务繁忙，稍后将自动补全字幕",
            503,
        )
        upstream = await asyncio.to_thread(qwen_realtime.connect, rt.settings, language)
        reader = asyncio.create_task(receive_provider(upstream, provider_epoch))
        while True:
            message = await asyncio.wait_for(ws.receive(), timeout=30)
            if message["type"] == "websocket.disconnect":
                raise WebSocketDisconnect()
            data = message.get("bytes")
            if data is not None:
                require(
                    0 < len(data) <= 32768 and len(data) % 2 == 0, "MEDIA_INVALID_FORMAT", "实时音频格式无效"
                )
                require(pcm_bytes + len(data) <= RECORDING_MAX_MS * 32,
                        "MEDIA_TOO_LONG", "回答超过本场面试可用时长")
                # Rotate the upstream ASR task, never the candidate's answer or
                # client connection. Keep final text, order and proof across tasks.
                if provider_bytes >= ASR_CHUNK_SECONDS * 32000:
                    await asyncio.to_thread(upstream.send, json.dumps({"type": "session.finish", "event_id": new_id()}))
                    await asyncio.wait_for(completed.wait(), timeout=10)
                    require(not failure, "LIVE_ASR_UNAVAILABLE", "实时识别连接暂不可用", 503)
                    await reader
                    await asyncio.to_thread(upstream.close)
                    completed.clear()
                    provider_epoch += 1
                    provider_bytes = 0
                    upstream = await asyncio.to_thread(qwen_realtime.connect, rt.settings, language)
                    reader = asyncio.create_task(receive_provider(upstream, provider_epoch))
                pcm_bytes += len(data)
                provider_bytes += len(data)
                pcm_digest.update(data)
                estimated = round(pcm_bytes / 32000 / 60 * rt.settings.asr_cost_per_minute)
                require(
                    initial_cost + estimated < rt.settings.provider_cost_limit_microunits
                    and daily_cost + estimated < rt.settings.global_daily_cost_limit_microunits,
                    "AI_COST_LIMIT",
                    "AI 成本预算已用完",
                    403,
                )
                if time.monotonic() - last_check >= 5:
                    await asyncio.to_thread(authorize, token, requested_turn)
                    last_check = time.monotonic()
                await asyncio.to_thread(
                    upstream.send,
                    json.dumps(
                        {
                            "type": "input_audio_buffer.append",
                            "event_id": new_id(),
                            "audio": base64.b64encode(data).decode(),
                        }
                    ),
                )
            elif json.loads(message.get("text") or "{}").get("type") == "boundary.check":
                schedule_analysis(force=True)
            elif json.loads(message.get("text") or "{}").get("type") == "speech.started":
                revision += 1
            elif json.loads(message.get("text") or "{}").get("type") == "finish":
                await asyncio.to_thread(
                    upstream.send, json.dumps({"type": "session.finish", "event_id": new_id()})
                )
                await asyncio.wait_for(completed.wait(), timeout=10)
                require(not failure, "LIVE_ASR_UNAVAILABLE", "实时字幕连接中断，将使用回答后的转写", 503)
                await asyncio.to_thread(authorize, token, requested_turn)
                text = "".join(pieces.values())
                require(
                    text.strip() and len(final_items) == len(pieces),
                    "LIVE_ASR_UNAVAILABLE",
                    "实时转写尚未完成",
                    503,
                )
                proof_id = new_id()
                if not practice_scope:
                    rt.cache.put(
                        f"live-asr:{uid}:{turn_id}:{proof_id}",
                        rt.security.encrypt(json.dumps(
                            {"text": text, "sha256": pcm_digest.hexdigest()}, ensure_ascii=False)),
                        600,
                    )
                    rt.cache.put(f"live-asr-latest:{uid}:{turn_id}", proof_id, 600)
                await send_event({"type": "complete", "text": text, "transcript_id": proof_id})
                success = True
                break
    except WebSocketDisconnect:
        pass
    except Exception as exc:
        with suppress(RuntimeError, WebSocketDisconnect):
            await send_event(
                {
                    "type": "error",
                    "code": exc.code if isinstance(exc, BusinessError) else "LIVE_ASR_UNAVAILABLE",
                    "message": "实时字幕暂不可用，录制继续，回答后将自动补全字幕。",
                }
            )
    finally:
        if acquired:
            transcription_slots.release()
        if analysis_task:
            analysis_task.cancel()
            with suppress(asyncio.CancelledError, RuntimeError):
                await analysis_task
        if upstream:
            with suppress(OSError, WebSocketException):
                await asyncio.to_thread(upstream.close)
        if reader:
            reader.cancel()
            with suppress(asyncio.CancelledError):
                await reader
        if uid:
            with rt.db.session() as db:
                if db.get(User, uid):
                    duration = round(pcm_bytes / 32)
                    db.add(
                        AICallLog(
                            user_id=uid,
                            interview_id=interview_id,
                            turn_id=turn_id if not practice_scope and db.get(Turn, turn_id) else None,
                            provider="compatible",
                            model=rt.settings.realtime_asr_model,
                            call_type="asr",
                            latency_ms=round((time.monotonic() - started) * 1000),
                            status="SUCCEEDED" if success else "FAILED",
                            input_tokens=0,
                            output_tokens=0,
                            cost_microunits=round(duration * rt.settings.asr_cost_per_minute / 60000),
                            units={
                                "asr_duration_ms": duration,
                                "asr_provider": "qwen-realtime",
                                "cost_source": "configured_rate",
                                **({"practice_session_id": practice_scope.sid} if practice_scope else {}),
                            },
                        )
                    )
        with suppress(RuntimeError, WebSocketDisconnect):
            await ws.close()
