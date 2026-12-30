import base64
from datetime import timedelta

from sqlalchemy import func, select

from app.core.security import utcnow
from app.db.models import MediaAsset
from tests.conftest import data, login
from tests.test_media_identity import SpeechFixture, wav_bytes
from tests.test_question_practice import seed, start


def test_question_audio_is_owner_scoped_cached_and_recreated_after_expiry(client):
    headers, uid = login(client)
    other, _ = login(client, "other")
    company, questions = seed(client, 1)
    session = data(start(client, headers, company, questions[0], "start"))

    class Speech(SpeechFixture):
        tts_calls = 0

        def invoke(self, operation, payload, schema):
            if operation == "tts":
                self.tts_calls += 1
                assert payload["text"] == session["rounds"][0]["question"]
                return {"data": {"audio_base64": base64.b64encode(wav_bytes()).decode(), "mime_type": "audio/wav"}}
            return super().invoke(operation, payload, schema)

    rt = client.app.state.runtime
    rt.provider = provider = Speech()
    path = f"/api/v1/question-practice/sessions/{session['id']}/rounds/1/audio"
    assert client.post(path, headers=other).status_code == 404
    missing = path.replace("/rounds/1/", "/rounds/3/")
    assert client.post(missing, headers=headers).status_code == 404
    first = data(client.post(path, headers=headers))
    second = data(client.post(path, headers=headers))
    assert first["id"] == second["id"] and provider.tts_calls == 1
    assert first["media_type"] == "TTS" and first["download_url"]
    assert client.get(first["download_url"]).content == wav_bytes()
    assert first["playback_url"].startswith(path + "/content")
    playback = client.get(first["playback_url"], headers=headers)
    assert playback.status_code == 200 and playback.content == wav_bytes()
    assert playback.headers["content-type"] == "audio/wav"
    assert "no-store" in playback.headers["cache-control"]
    assert client.get(first["playback_url"]).status_code == 401
    assert client.get(first["playback_url"], headers=other).status_code == 404
    with rt.db.session() as db:
        assert db.scalar(select(func.count()).select_from(MediaAsset).where(MediaAsset.user_id == uid)) == 1
        db.get(MediaAsset, first["id"]).expires_at = utcnow() - timedelta(seconds=1)
    assert client.get(first["playback_url"], headers=headers).status_code == 410
    assert provider.tts_calls == 1  # GET never incurs synthesis charges.
    renewed = data(client.post(path, headers=headers))
    assert renewed["id"] != first["id"] and provider.tts_calls == 2
    data(client.delete("/api/v1/users/me/consents/AI_PROCESSING", headers=headers))
    assert client.post(path, headers=headers).status_code == 403
    assert client.get(first["playback_url"], headers=headers).status_code == 403
    assert provider.tts_calls == 2


def test_unavailable_speech_does_not_change_answer_or_create_empty_asset(client):
    headers, uid = login(client)
    company, questions = seed(client, 1)
    session = data(start(client, headers, company, questions[0], "start"))
    path = f"/api/v1/question-practice/sessions/{session['id']}"
    response = client.post(path + "/rounds/1/audio", headers=headers)
    assert response.status_code == 503 and response.json()["code"] == "PRACTICE_SPEECH_UNAVAILABLE"
    current = data(client.get(path, headers=headers))
    assert current["rounds"] == session["rounds"] and current["status"] == "IN_PROGRESS"
    with client.app.state.runtime.db.session() as db:
        assert db.scalar(select(func.count()).select_from(MediaAsset).where(MediaAsset.user_id == uid)) == 0


def test_practice_closing_is_readable_and_playable_once_the_answer_is_submitted(client):
    headers, _ = login(client)
    other, _ = login(client, "practice-closing-other")
    company, questions = seed(client, 1)
    session = data(start(client, headers, company, questions[0], "start"))
    path = f"/api/v1/question-practice/sessions/{session['id']}"
    assert session["closing_message"] is None
    assert client.post(path + "/closing-audio", headers=headers).status_code == 409

    class Speech(SpeechFixture):
        calls = 0

        def invoke(self, operation, payload, schema):
            if operation == "tts":
                self.calls += 1
                assert "大厂真题实操" in payload["text"]
                return {"data": {"audio_base64": base64.b64encode(wav_bytes()).decode(), "mime_type": "audio/wav"}}
            return super().invoke(operation, payload, schema)

    client.app.state.runtime.provider = provider = Speech()
    ended = data(client.post(path + "/answers", headers={**headers, "Idempotency-Key": "end"},
                             json={"round_no": 1, "text": "我会验证缓存的延迟与命中率。", "end_session": True}))
    assert "祝您求职顺利" in ended["closing_message"]
    first = data(client.post(path + "/closing-audio", headers=headers))
    second = data(client.post(path + "/closing-audio", headers=headers))
    assert first["id"] == second["id"] and provider.calls == 1
    assert client.get(first["playback_url"], headers=headers).content == wav_bytes()
    assert client.get(first["playback_url"], headers=other).status_code == 404
    assert client.post(path + "/closing-audio", headers=other).status_code == 404
    assert len(data(client.get(path, headers=headers))["rounds"]) == 1
