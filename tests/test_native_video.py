import io
import os
import subprocess
import wave
from pathlib import Path
from uuid import UUID

import pytest

from app.core.errors import BusinessError
from app.db.models import MediaAsset
from app.modules.media.service import MediaService, inspect_media
from app.providers.video_mux import mux_answer
from app.schemas.contracts import UploadComplete, UploadInput
from tests.conftest import data, interview, login


@pytest.fixture
def native_media(tmp_path, monkeypatch):
    tools = Path(__file__).parents[1] / "var/tools/ffmpeg"
    monkeypatch.setenv("PATH", str(tools) + os.pathsep + os.environ.get("PATH", ""))
    path = tmp_path / "silent.mp4"
    # Synthetic silent fixtures only; no user media or generated speech.
    subprocess.run(
        [
            "ffmpeg",
            "-nostdin",
            "-v",
            "error",
            "-f",
            "lavfi",
            "-i",
            "color=c=black:s=360x640:r=15:d=1",
            "-an",
            "-c:v",
            "libx264",
            str(path),
        ],
        check=True,
    )
    audio = io.BytesIO()
    with wave.open(audio, "wb") as wav:
        wav.setnchannels(1)
        wav.setsampwidth(2)
        wav.setframerate(16000)
        wav.writeframes(b"\0\0" * 16000)
    return path.read_bytes(), audio.getvalue()


def test_native_canvas_video_is_muxed_with_the_accepted_answer_and_retriable(client, native_media):
    headers, uid = login(client)
    row = interview(client, headers, config={"mode": "VIDEO"})
    assert row["conversation_features"]["native_video_mux"]
    data(client.post(f"/api/v1/interviews/{row['id']}/start", headers=headers))
    video, audio = native_media
    rt = client.app.state.runtime
    metadata = dict(interview_id=row["id"], turn_id=row["current_question"]["id"], duration_ms=1000)
    with rt.db.session() as db:
        svc = MediaService(rt, db, uid)
        a = svc.upload(
            UploadInput(
                filename="answer.wav",
                content_type="audio/wav",
                media_type="AUDIO",
                size=len(audio),
                **metadata,
            )
        )
        audio_row = db.get(MediaAsset, a["asset_id"])
        rt.storage.put(audio_row.object_key, audio, "audio/wav")
        svc.complete(audio_row.id, UploadComplete())
        v = svc.upload(
            UploadInput(
                filename="answer.mp4",
                content_type="video/mp4",
                media_type="VIDEO",
                size=len(video),
                **metadata,
            )
        )
        video_row = db.get(MediaAsset, v["asset_id"])
        rt.storage.put(video_row.object_key, video, "video/mp4")
        before = video_row.object_key
        result = svc.complete(video_row.id, UploadComplete(audio_asset_id=audio_row.id))
        combined = rt.storage.read(video_row.object_key)
        assert UUID(Path(video_row.object_key).stem).version == 4
        assert result["status"] == "READY"
        assert inspect_media(combined, "video/mp4", "VIDEO") >= 950
        assert result["size_bytes"] == len(combined)
        assert not rt.storage.path(before).exists()
        again = svc.complete(video_row.id, UploadComplete(audio_asset_id=audio_row.id))
        assert {k: v for k, v in again.items() if k != "download_url"} == {k: v for k, v in result.items() if k != "download_url"}
        assert again["download_url"] and result["download_url"]
    other, _ = login(client, "not-the-owner")
    assert (
        client.post(
            f"/api/v1/media/{v['asset_id']}/complete", headers=other, json={"audio_asset_id": a["asset_id"]}
        ).status_code
        == 404
    )


def test_deferred_video_mux_is_durable_idempotent_and_runs_outside_the_upload_request(client, native_media, monkeypatch):
    from sqlalchemy import func, select

    from app.db.models import Task
    from app.providers import video_mux
    from app.workers.processor import process_task

    headers, uid = login(client)
    row = interview(client, headers, config={"mode": "VIDEO"})
    data(client.post(f"/api/v1/interviews/{row['id']}/start", headers=headers))
    video, audio = native_media
    rt = client.app.state.runtime
    metadata = dict(interview_id=row["id"], turn_id=row["current_question"]["id"], duration_ms=1000)
    with rt.db.session() as db:
        svc = MediaService(rt, db, uid)
        a = svc.upload(UploadInput(filename="answer.wav", content_type="audio/wav", media_type="AUDIO", size=len(audio), **metadata))
        audio_row = db.get(MediaAsset, a["asset_id"])
        rt.storage.put(audio_row.object_key, audio, "audio/wav")
        svc.complete(audio_row.id, UploadComplete())
        v = svc.upload(UploadInput(filename="answer.mp4", content_type="video/mp4", media_type="VIDEO", size=len(video), **metadata))
        video_row = db.get(MediaAsset, v["asset_id"])
        rt.storage.put(video_row.object_key, video, "video/mp4")
        original = video_mux.mux_answer
        monkeypatch.setattr(video_mux, "mux_answer", lambda *a, **k: pytest.fail("上传请求不应执行FFmpeg"))
        request = UploadComplete(audio_asset_id=audio_row.id, defer_processing=True)
        result = svc.complete(video_row.id, request)
        again = svc.complete(video_row.id, request)
        assert result["processing_task_id"] == again["processing_task_id"]
        assert result["processing"] is True and video_row.status == "PENDING_UPLOAD"
        assert db.scalar(select(func.count()).select_from(Task).where(Task.event_type == "PROCESS_VIDEO")) == 1
    monkeypatch.setattr(video_mux, "mux_answer", original)
    assert process_task(rt, result["processing_task_id"])
    with rt.db.session() as db:
        assert db.get(Task, result["processing_task_id"]).status == "SUCCEEDED"
        assert db.get(MediaAsset, v["asset_id"]).status == "READY"


def test_mux_rejects_non_mp4_without_invoking_a_decoder():
    with pytest.raises(BusinessError) as failure:
        mux_answer(b"#EXTM3U file:///etc/passwd", b"", 1000)
    assert failure.value.code == "MEDIA_INVALID_FORMAT"


def test_mux_uses_same_turn_audio_only(client, native_media):
    headers, uid = login(client)
    first = interview(client, headers, config={"mode": "VIDEO"})
    second = interview(client, headers, config={"mode": "VIDEO"}, key="second")
    for row in (first, second):
        data(client.post(f"/api/v1/interviews/{row['id']}/start", headers=headers))
    video, audio = native_media
    rt = client.app.state.runtime
    with rt.db.session() as db:
        svc = MediaService(rt, db, uid)
        ids = []
        for row, payload, kind, mime, name in (
            (first, audio, "AUDIO", "audio/wav", "answer.wav"),
            (second, video, "VIDEO", "video/mp4", "answer.mp4"),
        ):
            ticket = svc.upload(
                UploadInput(
                    filename=name,
                    content_type=mime,
                    media_type=kind,
                    size=len(payload),
                    duration_ms=1000,
                    interview_id=row["id"],
                    turn_id=row["current_question"]["id"],
                )
            )
            asset = db.get(MediaAsset, ticket["asset_id"])
            rt.storage.put(asset.object_key, payload, mime)
            ids.append(asset.id)
        svc.complete(ids[0], UploadComplete())
        with pytest.raises(BusinessError) as failure:
            svc.complete(ids[1], UploadComplete(audio_asset_id=ids[0]))
        assert failure.value.code == "MEDIA_INVALID_SCOPE"


def test_video_segment_mux_crops_the_corresponding_range_from_the_complete_answer(client, native_media):
    headers, uid = login(client)
    row = interview(client, headers, config={"mode": "VIDEO"})
    data(client.post(f"/api/v1/interviews/{row['id']}/start", headers=headers))
    video, short_audio = native_media
    out = io.BytesIO()
    with wave.open(io.BytesIO(short_audio), "rb") as source, wave.open(out, "wb") as target:
        target.setparams(source.getparams())
        target.writeframes(source.readframes(source.getnframes()) * 3)
    rt = client.app.state.runtime
    with rt.db.session() as db:
        svc = MediaService(rt, db, uid)
        metadata = {"interview_id": row["id"], "turn_id": row["current_question"]["id"]}
        audio = out.getvalue()
        ticket = svc.upload(UploadInput(filename="full.wav", content_type="audio/wav", media_type="AUDIO",
                                        size=len(audio), duration_ms=3000, **metadata))
        audio_row = db.get(MediaAsset, ticket["asset_id"])
        rt.storage.put(audio_row.object_key, audio, "audio/wav")
        svc.complete(audio_row.id, UploadComplete())
        ticket = svc.upload(UploadInput(filename="segment.mp4", content_type="video/mp4", media_type="VIDEO",
                                        size=len(video), duration_ms=1000, **metadata))
        video_row = db.get(MediaAsset, ticket["asset_id"])
        rt.storage.put(video_row.object_key, video, "video/mp4")
        result = svc.complete(video_row.id, UploadComplete(audio_asset_id=audio_row.id, audio_offset_ms=2000))
        assert result["status"] == "READY" and 950 <= result["duration_ms"] <= 1100
