import base64
import hashlib
import io
import json
import subprocess
import wave
from pathlib import Path
from types import SimpleNamespace

import httpx

from app.providers.audio_chunks import wav_chunks
from app.providers.compatible import CompatibleProvider
from app.schemas.contracts import Transcript
from tests.conftest import data, interview, login
from tests.test_media_identity import upload
from tests.test_qwen_asr import completion, settings


def recording(seconds=241):
    pcm = b"\x01\x00" * (seconds - 1) * 16000 + b"\x02\x00" * 16000
    out = io.BytesIO()
    with wave.open(out, "wb") as audio:
        audio.setnchannels(1)
        audio.setsampwidth(2)
        audio.setframerate(16000)
        audio.writeframes(pcm)
    return out.getvalue(), pcm


def test_long_answer_is_split_without_losing_or_duplicating_the_tail():
    source, expected = recording()
    chunks = list(wav_chunks(source, "audio/wav"))
    recovered, durations = [], []
    for chunk in chunks:
        with wave.open(io.BytesIO(chunk), "rb") as audio:
            durations.append(audio.getnframes() / audio.getframerate())
            recovered.append(audio.readframes(audio.getnframes()))
    assert durations == [60, 60, 60, 60, 1]
    assert b"".join(recovered) == expected


def test_s3_read_allows_the_same_recording_size_as_upload_validation():
    from app.core.media_limits import RECORDING_MAX_BYTES
    from app.providers.storage import S3Storage

    requested = []
    storage = object.__new__(S3Storage)
    storage.settings = SimpleNamespace(max_upload_bytes=32 * 1024 * 1024, s3_bucket="synthetic")
    storage.client = SimpleNamespace(get_object=lambda **_: {"Body": SimpleNamespace(read=lambda size: (requested.append(size), b"complete")[1])})
    assert storage.read("long-recording") == b"complete"
    assert requested == [RECORDING_MAX_BYTES + 1]


def test_qwen_long_asr_aggregates_all_segments_in_order_and_accounts_full_duration(monkeypatch):
    source, _ = recording()
    provider = CompatibleProvider(settings(), SimpleNamespace(read=lambda _: source))
    seen = []

    def transcribe(path, **kwargs):
        assert path == "/chat/completions"
        encoded = kwargs["json"]["messages"][0]["content"][0]["input_audio"]["data"].split(",", 1)[1]
        with wave.open(io.BytesIO(base64.b64decode(encoded)), "rb") as audio:
            seen.append(audio.getnframes())
        return httpx.Response(200, json=completion(f"第{len(seen)}段完整回答。"))

    monkeypatch.setattr(provider, "request", transcribe)
    result = provider.invoke("asr", {"object_key": "synthetic", "mime_type": "audio/wav",
                                     "duration_ms": 241000, "language": "zh-CN"}, Transcript)
    assert len(seen) == 5 and seen[-1] == 16000
    assert result["data"]["text"] == "\n".join(f"第{i}段完整回答。" for i in range(1, 6))
    assert Transcript.model_validate(result["data"]).duration_ms == 241000
    assert result["usage"]["input_tokens"] == 125
    assert result["usage"]["units"]["asr_chunks"] == 5
    assert result["usage"]["cost_microunits"] == 2410


def test_upload_complete_and_answer_submission_accept_more_than_three_minutes(client):
    headers, _ = login(client)
    row = interview(client, headers, config={"mode": "VOICE"})
    data(client.post(f"/api/v1/interviews/{row['id']}/start", headers=headers))
    source, _ = recording()
    ticket = upload(client, headers, source, {"filename": "long-answer.wav", "content_type": "audio/wav",
                    "media_type": "AUDIO", "duration_ms": 241000,
                    "interview_id": row["id"], "turn_id": row["current_question"]["id"]})
    response = client.post(f"/api/v1/interviews/{row['id']}/turns/{row['current_question']['id']}/submit",
                           headers={**headers, "Idempotency-Key": "long-answer"},
                           json={"asset_id": ticket["asset_id"], "client_duration_ms": 241000})
    assert response.status_code == 202, response.text
    turns = data(client.get(f"/api/v1/interviews/{row['id']}/turns", headers=headers))["items"]
    assert turns[0]["status"] == "COMPLETED"
    assert turns[0]["answer_media"]["duration_ms"] == 241000


def test_compressed_audio_is_decoded_past_the_old_three_minute_cutoff():
    ffmpeg = str(Path(__file__).parents[1] / "var/tools/ffmpeg/ffmpeg")
    source = subprocess.run([ffmpeg, "-nostdin", "-v", "error", "-f", "lavfi", "-i",
                             "anullsrc=r=16000:cl=mono", "-t", "241", "-c:a", "libopus", "-f", "webm", "pipe:1"],
                            check=True, capture_output=True, timeout=30).stdout
    frames = 0
    for chunk in wav_chunks(source, "audio/webm", ffmpeg_bin=ffmpeg):
        with wave.open(io.BytesIO(chunk), "rb") as audio:
            assert audio.getnframes() <= 60 * 16000
            frames += audio.getnframes()
    assert frames >= 241 * 16000


def test_live_asr_rotates_upstream_tasks_and_retains_one_complete_audio_bound_proof(client, monkeypatch):
    from app.providers import qwen_realtime
    from tests.test_live_conversation import FakeASRSocket, setup

    headers, uid, row, _ = setup(client)
    rt = client.app.state.runtime
    rt.settings.provider_mode, rt.settings.asr_provider = "compatible", "qwen"
    rt.settings.realtime_asr_url = "wss://test.invalid/realtime"
    connections = []

    def connect(*_):
        value = FakeASRSocket()
        connections.append(value)
        return value

    monkeypatch.setattr(qwen_realtime, "connect", connect)
    frame = b"\x01\x00" * 16000
    with client.websocket_connect(f"/api/v1/interviews/{row['id']}/live-transcription") as ws:
        ws.send_json({"token": headers["Authorization"][7:], "turn_id": row["current_question"]["id"]})
        assert ws.receive_json()["type"] == "ready"
        for _ in range(241):
            ws.send_bytes(frame)
            while True:
                event = ws.receive_json()
                assert event["type"] != "error", event
                if event["type"] == "caption" and event["text"].endswith("我负责组件开发"):
                    break
        ws.send_json({"type": "finish"})
        while (event := ws.receive_json())["type"] != "complete":
            assert event["type"] != "error", event
    assert len(connections) == 5
    assert event["text"] == "我负责组件开发。" * 5
    proof = json.loads(rt.security.decrypt(rt.cache.get(f"live-asr:{uid}:{row['current_question']['id']}:{event['transcript_id']}")))
    assert proof["sha256"] == hashlib.sha256(frame * 241).hexdigest()
