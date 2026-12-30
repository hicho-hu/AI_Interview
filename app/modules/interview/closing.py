from datetime import timedelta

from app.core.errors import BusinessError, require
from app.core.security import new_id, utcnow
from app.db.interview_repository import closing_audio, closing_interview
from app.db.models import MediaAsset
from app.modules.identity.service import IdentityService
from app.modules.interview.pacing import closing_text
from app.modules.media.service import MediaService
from app.modules.shared import Service
from app.providers.ai import decode_audio
from app.providers.live import live_sink, publish
from app.schemas.contracts import SynthesizedAudio


class ClosingService(Service):
    def asset(self, row):
        return closing_audio(self.db, row.id, self.uid)

    def view(self, row):
        ended = row.status in ("FINISHING", "COMPLETED", "REPORT_FAILED")
        asset = self.asset(row) if ended and row.mode != "TEXT" else None
        return {
            "closing_message": closing_text(row.config_json["language"]) if ended else None,
            "closing_audio": {
                **MediaService(self.rt, self.db, self.uid).view(asset),
                "playback_url": f"/api/v1/interviews/{row.id}/closing-audio/content",
            } if asset else None,
        }

    def finished_interview(self, interview_id, *, lock=False):
        row = closing_interview(self.db, interview_id, self.uid, lock=lock)
        require(row, "RESOURCE_NOT_FOUND", "面试不存在", 404)
        require(row.status in ("FINISHING", "COMPLETED", "REPORT_FAILED"),
                "INTERVIEW_INVALID_STATE", "面试尚未结束", 409)
        return row

    def retry_speech(self, interview_id):
        # Serialize regeneration against other playback recovery requests.
        row = self.finished_interview(interview_id, lock=True)
        if row.mode != "TEXT" and not self.asset(row):
            IdentityService(self.rt, self.db, self.uid).require_consents("PRIVACY", "TERMS", "AI_PROCESSING")
            return self.ensure(row)
        return self.view(row)

    def content(self, interview_id):
        row = self.finished_interview(interview_id)
        asset = self.asset(row) if row.mode != "TEXT" else None
        require(asset, "INTERVIEW_CLOSING_AUDIO_UNAVAILABLE", "结束语音频暂不可用", 410)
        audio = self.rt.storage.read(asset.object_key)
        require(0 < len(audio) <= 10 * 1024 * 1024, "MEDIA_INVALID_FORMAT", "结束语音频无效", 502)
        return audio, asset.mime_type

    def ensure(self, row):
        text = closing_text(row.config_json["language"])
        publish("closing", text=text)
        if row.mode == "TEXT" or self.asset(row):
            return self.view(row)
        # Closing speech is played after the last answer is committed. Never stream
        # it as audio belonging to the preceding question.
        token = live_sink.set(None)
        try:
            output = self.rt.ai(
                self.db,
                self.uid,
                "tts",
                {"text": text, "language": row.config_json["language"]},
                SynthesizedAudio,
                row.id,
                request_id=self.rid,
            )
            audio = decode_audio(output["audio_base64"])
            if audio:
                require(
                    len(audio) <= 10 * 1024 * 1024 and output["mime_type"] in ("audio/mpeg", "audio/wav"),
                    "AI_OUTPUT_INVALID",
                    "结束语音频格式无效",
                    502,
                )
                identifier = new_id()
                ext = "wav" if output["mime_type"] == "audio/wav" else "mp3"
                key = f"{self.rt.settings.environment}/users/{self.uid}/tts/{identifier}.{ext}"
                if self.rt.settings.storage_backend == "oss":
                    key = f"ai-interview/user/{self.uid}/generated/{identifier}.{ext}"
                self.rt.storage.put(key, audio, output["mime_type"])
                self.db.add(
                    MediaAsset(
                        id=identifier,
                        user_id=self.uid,
                        interview_id=row.id,
                        media_type="TTS",
                        filename=f"closing-{row.id}.{ext}",
                        object_key=key,
                        mime_type=output["mime_type"],
                        size_bytes=len(audio),
                        status="READY",
                        expires_at=utcnow() + timedelta(days=self.rt.settings.media_retention_days),
                    )
                )
                self.db.flush()
        except (BusinessError, OSError):
            # Text remains available when speech synthesis is temporarily unavailable.
            pass
        finally:
            live_sink.reset(token)
        return self.view(row)
