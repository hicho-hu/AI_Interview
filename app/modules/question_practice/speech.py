from datetime import timedelta

from app.core.errors import require
from app.core.security import new_id, utcnow
from app.db import question_practice_repository as repo
from app.db.models import MediaAsset
from app.modules.identity.service import IdentityService
from app.modules.media.service import MediaService, inspect_media
from app.modules.shared import Service
from app.providers.ai import decode_audio
from app.schemas.contracts import SynthesizedAudio


class PracticeSpeechService(Service):
    def question(self, sid, round_no, *, lock=False):
        row = repo.owned_session(self.db, sid, self.uid, lock=lock)
        require(row["status"] != "CANCELLED", "RESOURCE_NOT_FOUND", "作答记录不存在", 404)
        IdentityService(self.rt, self.db, self.uid).require_consents("PRIVACY", "TERMS", "AI_PROCESSING")
        content = self.decrypt_json(row["content_encrypted"], {})
        turn = next((turn for turn in content.get("rounds", []) if turn["round_no"] == round_no), None)
        require(turn, "PRACTICE_ROUND_NOT_FOUND", "问题不存在", 404)
        return content, turn

    def view(self, asset, sid, round_no):
        # Native clients download this authenticated, same-origin endpoint to a
        # temporary file. Never expose an access token in an audio URL.
        return {**MediaService(self.rt, self.db, self.uid).view(asset),
                "playback_url": f"/api/v1/question-practice/sessions/{sid}/rounds/{round_no}/audio/content"}

    def content(self, sid, round_no):
        _, turn = self.question(sid, round_no)
        asset = repo.cached_question_audio(self.db, self.uid, turn.get("question_audio_asset_id"))
        require(asset, "PRACTICE_SPEECH_UNAVAILABLE", "题目语音已过期，请重新点击播放", 410)
        audio = self.rt.storage.read(asset.object_key)
        require(0 < len(audio) <= 10 * 1024 * 1024, "MEDIA_INVALID_FORMAT", "题目音频无效", 502)
        return audio, asset.mime_type

    def ensure(self, sid, round_no):
        # Serialize cache creation with answers so the encrypted round snapshot
        # cannot overwrite a concurrent submission. Replays return a fresh URL.
        content, turn = self.question(sid, round_no, lock=True)
        asset = repo.cached_question_audio(self.db, self.uid, turn.get("question_audio_asset_id"))
        if asset:
            return self.view(asset, sid, round_no)
        output = self.rt.ai(self.db, self.uid, "tts", {"text": turn["question"], "language": "zh-CN"},
                            SynthesizedAudio, request_id=self.rid)
        audio = decode_audio(output["audio_base64"])
        require(audio, "PRACTICE_SPEECH_UNAVAILABLE", "题目语音暂不可用，请稍后重试", 503)
        require(len(audio) <= 10 * 1024 * 1024 and output["mime_type"] in ("audio/mpeg", "audio/wav"),
                "AI_OUTPUT_INVALID", "题目音频格式或大小无效", 502)
        inspect_media(audio, output["mime_type"], "TTS")
        identifier = new_id()
        extension = "wav" if output["mime_type"] == "audio/wav" else "mp3"
        key = f"{self.rt.settings.environment}/users/{self.uid}/tts/{identifier}.{extension}"
        if self.rt.settings.storage_backend == "oss":
            key = f"ai-interview/user/{self.uid}/generated/{identifier}.{extension}"
        self.rt.storage.put(key, audio, output["mime_type"])
        asset = MediaAsset(id=identifier, user_id=self.uid, media_type="TTS", object_key=key,
                           filename=f"practice-question-{sid}-{round_no}.{extension}", mime_type=output["mime_type"],
                           size_bytes=len(audio), status="READY",
                           expires_at=utcnow() + timedelta(days=self.rt.settings.media_retention_days))
        self.db.add(asset)
        self.db.flush()
        turn["question_audio_asset_id"] = asset.id
        sessions = repo.table("question_practice_sessions")
        self.db.execute(sessions.update().where(sessions.c.id == sid).values(
            content_encrypted=self.encrypt_json(content), updated_at=utcnow()))
        self.audit("PRACTICE_QUESTION_AUDIO_GENERATED", sid)
        return self.view(asset, sid, round_no)
