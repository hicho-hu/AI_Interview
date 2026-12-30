import hashlib
import io
import json
import subprocess
import tempfile
import wave
from datetime import timedelta, timezone
from pathlib import Path
from types import SimpleNamespace
from uuid import UUID

from sqlalchemy import select

from app.core.errors import BusinessError, require
from app.core.media_limits import RECORDING_MAX_BYTES, RECORDING_MAX_MS
from app.core.security import new_id, utcnow
from app.db.models import Interview, MediaAsset, ResumeAsset, Turn
from app.db.repository import owned
from app.db.resume_repository import find_named_resume, lock_resume_library
from app.modules.identity.service import IdentityService
from app.modules.shared import Service

MIMES = {
    "RESUME": {
        "application/pdf": {".pdf"},
        "application/vnd.openxmlformats-officedocument.wordprocessingml.document": {".docx"},
    },
    "AUDIO": {
        "audio/wav": {".wav"},
        "audio/x-wav": {".wav"},
        "audio/mpeg": {".mp3"},
        "audio/mp4": {".m4a", ".mp4"},
        "audio/aac": {".aac"},
        "audio/webm": {".webm"},
    },
    "VIDEO": {"video/mp4": {".mp4"}, "video/webm": {".webm"}},
    "AVATAR": {"image/png": {".png"}, "image/jpeg": {".jpg", ".jpeg"}},
    "JD_IMAGE": {"image/png": {".png"}, "image/jpeg": {".jpg", ".jpeg"}},
}


MIMES["SESSION_AUDIO"] = MIMES["AUDIO"]
MIMES["PRACTICE_AUDIO"] = MIMES["AUDIO"]
MIMES["SESSION_VIDEO"] = MIMES["VIDEO"]
MIMES["SESSION_CAPTIONS"] = {"text/vtt": {".vtt"}}


def aware(value):
    return value.replace(tzinfo=timezone.utc) if value.tzinfo is None else value


def inspect_media(data, mime, kind, *, ffprobe_bin="ffprobe"):
    if kind == "SESSION_CAPTIONS":
        try:
            valid = len(data) <= 1024 * 1024 and data.decode("utf-8").startswith("WEBVTT\n")
        except UnicodeDecodeError:
            valid = False
        require(valid, "MEDIA_INVALID_FORMAT", "字幕必须为 UTF-8 WebVTT 文件", 415)
        return None
    if mime == "application/pdf":
        valid = data.startswith(b"%PDF-")
    elif "wordprocessingml" in mime:
        valid = data.startswith(b"PK\x03\x04")
    elif mime in ("audio/wav", "audio/x-wav"):
        valid = data.startswith(b"RIFF") and data[8:12] == b"WAVE"
    elif mime.endswith("/mp4"):
        valid = data[4:8] == b"ftyp"
    elif mime.endswith("/webm"):
        valid = data.startswith(b"\x1aE\xdf\xa3")
    elif mime == "audio/mpeg":
        valid = data.startswith(b"ID3") or data[:2] in (b"\xff\xfb", b"\xff\xf3", b"\xff\xf2")
    elif mime == "audio/aac":
        valid = data[:2] in (b"\xff\xf1", b"\xff\xf9")
    elif mime == "image/png":
        valid = data.startswith(b"\x89PNG\r\n\x1a\n")
    else:
        valid = data.startswith(b"\xff\xd8\xff")
    require(valid, "MEDIA_INVALID_FORMAT", "文件头与声明类型不符", 415)
    if kind == "AVATAR":
        require(len(data) <= 2 * 1024 * 1024, "MEDIA_TOO_LARGE", "头像最大 2 MB", 400)
        try:
            with tempfile.NamedTemporaryFile() as temp:
                temp.write(data)
                temp.flush()
                result = subprocess.run(
                    [ffprobe_bin, "-v", "error", "-show_streams", "-of", "json", temp.name],
                    capture_output=True,
                    timeout=10,
                    check=True,
                )
                streams = json.loads(result.stdout).get("streams", [])
            require(
                len(streams) == 1
                and streams[0].get("codec_name") in ("png", "mjpeg")
                and 0 < streams[0].get("width", 0) <= 2048
                and 0 < streams[0].get("height", 0) <= 2048,
                "MEDIA_INVALID_FORMAT",
                "头像须为不超过 2048×2048 的 PNG 或 JPEG",
                415,
            )
        except OSError as exc:
            raise BusinessError(
                "MEDIA_PROCESSOR_UNAVAILABLE", "头像处理服务暂不可用，请联系管理员", 503
            ) from exc
        except (subprocess.SubprocessError, ValueError, KeyError, TypeError) as exc:
            raise BusinessError("MEDIA_INVALID_FORMAT", "无法解码头像图片", 415) from exc
        return None
    if kind not in ("AUDIO", "VIDEO", "SESSION_AUDIO", "SESSION_VIDEO", "PRACTICE_AUDIO"):
        return None
    if mime in ("audio/wav", "audio/x-wav"):
        try:
            with wave.open(io.BytesIO(data)) as audio:
                return int(audio.getnframes() * 1000 / audio.getframerate())
        except (wave.Error, EOFError, ZeroDivisionError) as exc:
            raise BusinessError("MEDIA_INVALID_FORMAT", "WAV 文件无效", 415) from exc
    try:
        with tempfile.NamedTemporaryFile() as temp:
            temp.write(data)
            temp.flush()
            result = subprocess.run(
                [ffprobe_bin, "-v", "error", "-show_format", "-show_streams", "-of", "json", temp.name],
                capture_output=True,
                timeout=20,
                check=True,
            )
            info = json.loads(result.stdout)
            duration = info.get("format", {}).get("duration")
            if duration in (None, "N/A"):
                # Browser MediaRecorder WebM files can omit the container duration.
                # Measure all streams so a longer video cannot bypass the limit.
                result = subprocess.run(
                    [
                        ffprobe_bin,
                        "-v",
                        "error",
                        "-show_entries",
                        "packet=pts_time,duration_time",
                        "-of",
                        "json",
                        temp.name,
                    ],
                    capture_output=True,
                    timeout=20,
                    check=True,
                )
                packets = json.loads(result.stdout)["packets"]
                duration = max(float(p["pts_time"]) + float(p["duration_time"]) for p in packets) - min(
                    float(p["pts_time"]) for p in packets
                )
        streams = info.get("streams", [])
        require(
            any(s["codec_type"] == "audio" for s in streams), "MEDIA_INVALID_FORMAT", "媒体必须包含音轨", 415
        )
        if kind in ("VIDEO", "SESSION_VIDEO"):
            video = next((s for s in streams if s["codec_type"] == "video"), None)
            require(
                video and video.get("height", 0) <= 720 and video.get("width", 0) <= 1280,
                "MEDIA_INVALID_FORMAT",
                "视频须为 720p 或更低分辨率",
                415,
            )
        return int(float(duration) * 1000)
    except OSError as exc:
        raise BusinessError("MEDIA_PROCESSOR_UNAVAILABLE", "录音处理服务暂不可用，请联系管理员", 503) from exc
    except (
        subprocess.SubprocessError,
        ValueError,
        KeyError,
        TypeError,
        AttributeError,
        OverflowError,
    ) as exc:
        raise BusinessError("MEDIA_INVALID_FORMAT", "无法解码媒体文件", 415) from exc


class MediaService(Service):
    def listing(self, *, interview_id=None, turn_id=None, media_type=None, page=1, page_size=20):
        from app.db.media_repository import media_page

        rows, total = media_page(self.db, self.uid, interview_id=interview_id, turn_id=turn_id,
                                 media_type=media_type, page=page, page_size=page_size)
        return {"items": [self.view(row) for row in rows], "total": total, "page": page, "page_size": page_size}

    def upload_credentials(self, asset):
        from app.db.user_repository import upload_storage_owner
        from app.infrastructure.storage.sts_service import generate_sts_token

        require(asset.user_id == self.uid, "RESOURCE_NOT_FOUND", "文件不存在", 404)
        owner_key = upload_storage_owner(self.db, self.uid, asset.object_key)
        return generate_sts_token(owner_key, asset.object_key, self.rt)

    def upload(self, data, resume=False):
        kind = "RESUME" if resume else data.media_type
        IdentityService(self.rt, self.db, self.uid).require_consents("PRIVACY", "TERMS")
        if kind == "AVATAR":
            require(data.size <= 2 * 1024 * 1024, "MEDIA_TOO_LARGE", "头像最大 2 MB")
        if kind == "PRACTICE_AUDIO":
            from app.db.question_practice_repository import owned_session
            from app.modules.question_practice.entitlements import PracticeEntitlements

            IdentityService(self.rt, self.db, self.uid).require_consents("AI_PROCESSING", "MICROPHONE")
            require(data.practice_session_id and data.duration_ms, "MEDIA_PRACTICE_REQUIRED", "录音必须关联真题练习及有效时长")
            require(not data.interview_id and not data.turn_id, "MEDIA_INVALID_SCOPE", "真题录音不能关联模拟面试轮次")
            practice = owned_session(self.db, data.practice_session_id, self.uid)
            require(practice["status"] == "IN_PROGRESS", "PRACTICE_INVALID_STATE", "本次练习已结束", 409)
            require(PracticeEntitlements(self.rt, self.db, self.uid).rules()["voice_enabled"], "PRACTICE_VOICE_DISABLED", "语音作答暂未开放", 409)
            require(data.duration_ms <= RECORDING_MAX_MS, "MEDIA_TOO_LONG", "录音超过本场面试可用时长")
        session_recording = kind in ("SESSION_AUDIO", "SESSION_VIDEO", "SESSION_CAPTIONS")
        if session_recording:
            IdentityService(self.rt, self.db, self.uid).require_consents(
                "MICROPHONE", *(["CAMERA"] if kind == "SESSION_VIDEO" else [])
            )
            require(
                data.interview_id and data.duration_ms,
                "MEDIA_INTERVIEW_REQUIRED",
                "整场录制必须关联面试和时长",
            )
            interview = owned(self.db, Interview, data.interview_id, self.uid)
            require(
                not interview.deleted_at
                and interview.status
                in ("IN_PROGRESS", "PAUSED", "FINISHING", "COMPLETED", "REPORT_FAILED", "CANCELLED"),
                "INTERVIEW_INVALID_STATE",
                "当前面试不允许保存整场录制",
                409,
            )
            require(data.turn_id is None, "MEDIA_SESSION_SCOPE", "整场录制不能关联单题轮次")
            require(data.duration_ms <= 7200000, "MEDIA_TOO_LONG", "整场录制最长 2 小时")
        if kind in ("AUDIO", "VIDEO"):
            IdentityService(self.rt, self.db, self.uid).require_consents(
                "MICROPHONE", *(["CAMERA"] if kind == "VIDEO" else [])
            )
            require(
                data.interview_id and data.duration_ms, "MEDIA_INTERVIEW_REQUIRED", "音视频必须关联面试和时长"
            )
            interview = owned(self.db, Interview, data.interview_id, self.uid)
            turn = self.db.get(Turn, data.turn_id) if data.turn_id else None
            require(turn and turn.interview_id == interview.id, "RESOURCE_NOT_FOUND", "轮次不存在", 404)
            # Native video is exported after the realtime audio answer. Permit its
            # background upload after the interview closes, without reopening a turn.
            supplement = (
                kind == "VIDEO" and turn.answer_asset_id
                and turn.status == "COMPLETED"
                and interview.status in ("FINISHING", "COMPLETED", "REPORT_FAILED")
            )
            require(
                not interview.deleted_at and (interview.status in ("IN_PROGRESS", "PAUSED") or supplement),
                "INTERVIEW_INVALID_STATE",
                "当前面试不允许上传",
                409,
            )
            require(data.turn_id, "MEDIA_TURN_REQUIRED", "音视频必须关联轮次")
        require(
            "/" not in data.filename and "\\" not in data.filename and data.filename not in (".", ".."),
            "MEDIA_INVALID_FILENAME",
            "文件名无效",
        )
        ext = Path(data.filename).suffix.lower()
        require(
            ext in MIMES[kind].get(data.content_type, set()), "MEDIA_INVALID_FORMAT", "不支持的文件格式", 415
        )
        maximum = (
            RECORDING_MAX_BYTES
            if session_recording or kind in ("AUDIO", "VIDEO", "PRACTICE_AUDIO")
            else 10 * 1024 * 1024
            if kind in ("RESUME", "JD_IMAGE")
            else self.rt.settings.max_upload_bytes
        )
        require(data.size <= maximum, "MEDIA_TOO_LARGE", "文件超过限制", 413)
        if kind == "SESSION_CAPTIONS":
            require(data.size <= 1024 * 1024, "MEDIA_TOO_LARGE", "字幕文件最大 1 MB", 413)
        if kind in ("AUDIO", "VIDEO"):
            require(
                data.duration_ms and data.duration_ms <= RECORDING_MAX_MS,
                "MEDIA_TOO_LONG",
                "录制超过本场面试可用时长",
            )
        if kind == "RESUME":
            lock_resume_library(self.db, self.uid)
            existing = find_named_resume(self.db, self.uid, data.filename)
            if existing:
                asset = owned(self.db, MediaAsset, existing.asset_id, self.uid)
                require(
                    aware(asset.expires_at) > utcnow(),
                    "RESUME_EXPIRED",
                    "同名简历已过期，请先删除后重新上传",
                    409,
                )
                if asset.status == "READY":
                    return {
                        "asset_id": asset.id,
                        "resume_id": existing.id,
                        "reused": True,
                        "method": "EXISTING",
                        "upload_url": "",
                        "headers": {},
                        "expires_in": 0,
                    }
                # An incomplete upload may be retried with a newly exported file.
                # It has no accepted bytes yet; completing still verifies size and type.
                asset.size_bytes, asset.mime_type = data.size, data.content_type
                return {**self.upload_ticket(asset), "resume_id": existing.id}
        asset_id = new_id()
        row = MediaAsset(
            id=asset_id,
            user_id=self.uid,
            interview_id=data.interview_id
            if kind in ("AUDIO", "VIDEO", "SESSION_AUDIO", "SESSION_VIDEO", "SESSION_CAPTIONS")
            else None,
            turn_id=data.turn_id if kind in ("AUDIO", "VIDEO") else None,
            media_type=kind,
            practice_session_id=data.practice_session_id if kind == "PRACTICE_AUDIO" else None,
            filename=data.filename,
            mime_type=data.content_type,
            size_bytes=data.size,
            duration_ms=data.duration_ms,
            object_key=(
                f"ai-interview/user/{self.uid}/incoming/{asset_id}{ext}"
                if self.rt.settings.storage_backend == "oss"
                else f"{self.rt.settings.environment}/users/{self.uid}/{kind.lower()}/{asset_id}{ext}"
            ),
            expires_at=utcnow() + timedelta(days=self.rt.settings.media_retention_days),
        )
        self.db.add(row)
        self.db.flush()
        result = self.upload_ticket(row)
        if kind == "RESUME":
            parsed = ResumeAsset(user_id=self.uid, asset_id=row.id)
            self.db.add(parsed)
            self.db.flush()
            result["resume_id"] = parsed.id
        self.audit("MEDIA_UPLOAD_REQUESTED", row.id)
        return result

    def upload_ticket(self, row):
        cloud = self.rt.settings.storage_backend == "oss"
        result = {
            "asset_id": row.id,
            "upload_url": f"/api/v1/storage/sts-token?asset_id={row.id}"
            if cloud
            else self.rt.storage.url(row, "upload"),
            "method": "OSS_STS" if cloud else "PUT",
            "headers": {"Content-Type": row.mime_type},
            "expires_in": self.rt.settings.upload_url_seconds,
        }
        if cloud:
            result.update(storage_backend="oss", object_key=row.object_key)
        return result

    def direct_upload_ticket(self, asset_id):
        row = owned(self.db, MediaAsset, asset_id, self.uid)
        require(
            row.status == "PENDING_UPLOAD" and aware(row.expires_at) > utcnow(),
            "MEDIA_INVALID_STATE",
            "文件已完成上传或已过期",
            409,
        )
        identity = IdentityService(self.rt, self.db, self.uid)
        identity.require_consents("PRIVACY", "TERMS")
        if row.media_type in ("AUDIO", "VIDEO", "SESSION_AUDIO", "SESSION_VIDEO", "PRACTICE_AUDIO"):
            identity.require_consents(
                "MICROPHONE", *(["CAMERA"] if row.media_type in ("VIDEO", "SESSION_VIDEO") else [])
            )
        if row.media_type == "PRACTICE_AUDIO":
            identity.require_consents("AI_PROCESSING")
        signer = getattr(self.rt.storage, "direct_upload_url", None)
        return {
            "asset_id": row.id,
            "upload_url": signer(row) if signer else self.rt.storage.url(row, "upload"),
            "method": "PUT",
            "headers": {"Content-Type": row.mime_type},
            "expires_in": self.rt.settings.upload_url_seconds,
        }

    def complete(self, asset_id, data):
        row = owned(self.db, MediaAsset, asset_id, self.uid)
        require(data.audio_offset_ms is None or data.audio_asset_id,
                "MEDIA_INVALID_SCOPE", "分段合轨必须关联回答音轨")
        if data.audio_asset_id:
            from app.db.media_repository import lock_media

            require(row.media_type == "VIDEO" and row.mime_type == "video/mp4", "MEDIA_INVALID_SCOPE", "仅支持单轮 MP4 录像合轨")
            row = lock_media(self.db, asset_id, self.uid)
        if row.media_type == "RESUME":
            lock_resume_library(self.db, self.uid)
            self.db.refresh(row)
        require(aware(row.expires_at) > utcnow(), "MEDIA_EXPIRED", "媒体已过期", 410)
        if row.status == "READY":
            return self.view(row)
        if data.defer_processing and data.audio_asset_id:
            return self.queue_video_processing(row, data)
        require(row.status == "PENDING_UPLOAD", "MEDIA_INVALID_STATE", "媒体状态不可完成上传", 409)
        head = self.rt.storage.head(row.object_key)
        require(head["size"] == row.size_bytes, "MEDIA_SIZE_MISMATCH", "对象大小与声明不一致")
        require(
            not head.get("mime") or head["mime"] == row.mime_type,
            "MEDIA_INVALID_FORMAT",
            "对象 Content-Type 不一致",
            415,
        )
        require(not data.etag or data.etag.strip('"') == head["etag"], "MEDIA_ETAG_MISMATCH", "ETag 不一致")
        reader = getattr(self.rt.storage, "read_version", None)
        content = reader(row.object_key, head["etag"]) if reader else self.rt.storage.read(row.object_key)
        require(len(content) == row.size_bytes, "MEDIA_SIZE_MISMATCH", "上传文件内容大小发生变化")
        digest = hashlib.sha256(content).hexdigest()
        require(
            not data.checksum or data.checksum.lower() == digest, "MEDIA_CHECKSUM_MISMATCH", "SHA256 不一致"
        )
        staging = None
        if data.audio_asset_id:
            from app.providers.video_mux import mux_answer

            require(row.media_type == "VIDEO" and row.mime_type == "video/mp4", "MEDIA_INVALID_SCOPE", "仅支持单轮 MP4 录像合轨")
            IdentityService(self.rt, self.db, self.uid).require_consents("PRIVACY", "TERMS", "MICROPHONE", "CAMERA")
            audio = owned(self.db, MediaAsset, data.audio_asset_id, self.uid)
            require(
                audio.media_type == "AUDIO" and audio.status == "READY"
                and not audio.deleted_at and aware(audio.expires_at) > utcnow()
                and audio.interview_id == row.interview_id and audio.turn_id == row.turn_id,
                "MEDIA_INVALID_SCOPE", "合轨音频必须属于同一面试轮次且已经上传完成", 409,
            )
            interview = owned(self.db, Interview, row.interview_id, self.uid)
            require(not interview.deleted_at, "RESOURCE_NOT_FOUND", "面试不存在", 404)
            if data.audio_offset_ms is None:
                require(abs(audio.duration_ms - row.duration_ms) <= 1500, "MEDIA_DURATION_MISMATCH", "录像与回答录音时长不匹配")
            else:
                require(data.audio_offset_ms + row.duration_ms <= audio.duration_ms + 1500,
                        "MEDIA_DURATION_MISMATCH", "录像片段超出回答音轨范围")
            content = mux_answer(content, self.rt.storage.read(audio.object_key), row.duration_ms,
                                 ffmpeg_bin=self.rt.settings.ffmpeg_bin, ffprobe_bin=self.rt.settings.ffprobe_bin,
                                 maximum=RECORDING_MAX_BYTES,
                                 **({"audio_offset_ms": data.audio_offset_ms} if data.audio_offset_ms is not None else {}))
            # Never replace an incoming grant or an accepted object. A failed
            # transaction can retry from the original video with the same ticket.
            staging = str(Path(row.object_key).parent / (new_id() + ".mp4"))
            digest = hashlib.sha256(content).hexdigest()
        duration = inspect_media(
            content, row.mime_type, row.media_type, ffprobe_bin=self.rt.settings.ffprobe_bin
        )
        if duration is not None:
            require(
                0
                < duration
                <= RECORDING_MAX_MS,
                "MEDIA_TOO_LONG",
                "媒体实际时长超出范围",
            )
            require(
                abs(duration - row.duration_ms) <= max(1500, duration * 0.1),
                "MEDIA_DURATION_MISMATCH",
                "媒体实际时长与声明不一致",
            )
            row.duration_ms = duration
        target = SimpleNamespace(object_key=staging, mime_type=row.mime_type) if staging else row
        if staging:
            self.rt.storage.put(staging, content, row.mime_type)
            head = self.rt.storage.head(staging)
        original = row.object_key
        row.object_key = self.rt.storage.finalize(target, head["etag"])
        if staging:
            row.size_bytes = len(content)
            self.rt.storage.delete(original)
        row.checksum, row.etag, row.status = digest, head["etag"], "READY"
        if row.media_type == "RESUME":
            from app.modules.job_profile.service import ResumeService

            parsed = self.db.scalar(select(ResumeAsset).where(ResumeAsset.asset_id == row.id))
            parsed.parse_status = "PROCESSING"
            task = self.task("PARSE_RESUME", parsed.id)
            parsed.task_id = task.id
            # Bytes were already fetched and verified above. Index locally in the same request,
            # avoiding another object download, a worker round-trip and a generative model call.
            try:
                result = ResumeService(self.rt, self.db, self.uid, self.rid).parse(parsed, content)
            except BusinessError as exc:
                parsed.parse_status, task.status, task.error_code = "FAILED", "FAILED", exc.code
            else:
                task.status, task.result_encrypted = "SUCCEEDED", self.encrypt_json(result)
        self.audit("MEDIA_UPLOAD_COMPLETED", row.id)
        return self.view(row)

    def queue_video_processing(self, row, data):
        from app.db.media_repository import processing_video_task

        require(row.status == "PENDING_UPLOAD" and row.media_type == "VIDEO" and row.mime_type == "video/mp4",
                "MEDIA_INVALID_STATE", "当前媒体不可异步合轨", 409)
        IdentityService(self.rt, self.db, self.uid).require_consents("PRIVACY", "TERMS", "MICROPHONE", "CAMERA")
        audio = owned(self.db, MediaAsset, data.audio_asset_id, self.uid)
        require(audio.media_type == "AUDIO" and audio.status == "READY" and not audio.deleted_at
                and aware(audio.expires_at) > utcnow() and audio.interview_id == row.interview_id
                and audio.turn_id == row.turn_id, "MEDIA_INVALID_SCOPE", "合轨音频必须属于同一面试轮次", 409)
        interview = owned(self.db, Interview, row.interview_id, self.uid)
        require(not interview.deleted_at, "RESOURCE_NOT_FOUND", "面试不存在", 404)
        if data.audio_offset_ms is not None:
            require(data.audio_offset_ms + row.duration_ms <= audio.duration_ms + 1500,
                    "MEDIA_DURATION_MISMATCH", "录像片段超出回答音轨范围")
        payload = data.model_dump(exclude={"defer_processing"})
        if data.audio_offset_ms is None:
            payload.pop("audio_offset_ms", None)
        existing = processing_video_task(self.db, row.id)
        if existing:
            require(self.decrypt_json(existing.payload_encrypted) == payload,
                    "IDEMPOTENCY_CONFLICT", "同一视频不可更换合轨请求", 409)
            task = existing
        else:
            head = self.rt.storage.head(row.object_key)
            require(head["size"] == row.size_bytes, "MEDIA_SIZE_MISMATCH", "视频上传尚未完成")
            task = self.task("PROCESS_VIDEO", row.id, payload)
        return {**self.view(row), "processing": task.status != "SUCCEEDED", "processing_task_id": task.id,
                "processing_status": task.status}

    def view(self, row):
        valid = row.status == "READY" and aware(row.expires_at) > utcnow()
        offset = None
        recording = {}
        if row.media_type in ("SESSION_AUDIO", "SESSION_VIDEO", "SESSION_CAPTIONS"):
            # A resumed Web interview uploads separate recordings. The existing
            # client-generated filename carries the same UUID for all three tracks.
            suffix = "-" + row.media_type.removeprefix("SESSION_").lower()
            stem = Path(row.filename).stem
            if stem.startswith("interview-") and stem.endswith(suffix):
                try:
                    recording["recording_id"] = str(UUID(stem[len("interview-"):-len(suffix)]))
                except ValueError:
                    pass
            recording["created_at"] = aware(row.created_at).isoformat()
        if row.media_type == "VIDEO":
            from app.db.media_repository import processing_video_task

            task = processing_video_task(self.db, row.id)
            if task and task.user_id == self.uid:
                offset = self.decrypt_json(task.payload_encrypted, {}).get("audio_offset_ms")
        return {
            "id": row.id,
            "media_type": row.media_type,
            "interview_id": row.interview_id,
            "turn_id": row.turn_id,
            "status": "EXPIRED"
            if row.status == "READY" and aware(row.expires_at) <= utcnow()
            else row.status,
            "content_type": row.mime_type,
            "size_bytes": row.size_bytes,
            "duration_ms": row.duration_ms,
            **recording,
            **({"audio_offset_ms": offset} if offset is not None else {}),
            "checksum": row.checksum,
            "expires_at": str(row.expires_at),
            "download_url": self.rt.storage.url(row) if valid else None,
        }

    def delete(self, asset_id):
        row = owned(self.db, MediaAsset, asset_id, self.uid)
        if row.status not in ("DELETED", "DELETING"):
            row.status = "DELETING"
            self.task("DELETE_MEDIA", row.id)
            self.audit("MEDIA_DELETE_REQUESTED", row.id)
        return {"asset_id": row.id, "status": row.status}
