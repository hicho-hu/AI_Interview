from datetime import timedelta

from app.core.errors import BusinessError, require
from app.core.security import new_id, utcnow
from app.db.interview_repository import closing_audio
from app.db.models import MediaAsset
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
            "closing_audio": MediaService(self.rt, self.db, self.uid).view(asset) if asset else None,
        }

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
