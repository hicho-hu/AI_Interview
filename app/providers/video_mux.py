"""Combine native camera frames with the already accepted answer audio."""

import json
import math
import subprocess
import tempfile
from pathlib import Path

from app.core.errors import BusinessError, require
from app.core.media_limits import RECORDING_MAX_MS


def mux_answer(
    video, audio, duration_ms, *, ffmpeg_bin="ffmpeg", ffprobe_bin="ffprobe", maximum=32 * 1024 * 1024,
    audio_offset_ms=0,
):
    require(0 < duration_ms <= RECORDING_MAX_MS, "MEDIA_TOO_LONG", "录像超过本场面试可用时长")
    require(0 <= audio_offset_ms < RECORDING_MAX_MS, "MEDIA_DURATION_MISMATCH", "录像音轨起点无效")
    require(video[4:8] == b"ftyp", "MEDIA_INVALID_FORMAT", "视频必须为 MP4 格式", 415)
    try:
        with tempfile.TemporaryDirectory(prefix="answer-video-") as directory:
            root = Path(directory)
            (root / "video.mp4").write_bytes(video)
            (root / "audio.wav").write_bytes(audio)
            output = root / "combined.mp4"
            probe = subprocess.run(
                [
                    ffprobe_bin,
                    "-v",
                    "error",
                    "-protocol_whitelist",
                    "file,pipe",
                    "-f",
                    "mov",
                    "-show_format",
                    "-show_streams",
                    "-of",
                    "json",
                    str(root / "video.mp4"),
                ],
                capture_output=True,
                timeout=10,
                check=True,
            )
            info = json.loads(probe.stdout)
            source_duration = float(info.get("format", {}).get("duration", 0))
            require(
                math.isfinite(source_duration) and 0 < source_duration <= RECORDING_MAX_MS / 1000,
                "MEDIA_TOO_LONG",
                "录像实际时长超出范围",
                415,
            )
            stream = next(
                (stream for stream in info.get("streams", []) if stream.get("codec_type") == "video"), None
            )
            require(
                stream and 0 < stream.get("width", 0) <= 1280 and 0 < stream.get("height", 0) <= 720,
                "MEDIA_INVALID_FORMAT",
                "录像须包含720p或更低分辨率画面",
                415,
            )
            factor = duration_ms / 1000 / source_duration
            require(
                0.5 <= factor <= 2,
                "MEDIA_DURATION_MISMATCH",
                "录像丢帧过多，无法与回答录音对齐，请重试保存",
                415,
            )
            subprocess.run(
                [
                    ffmpeg_bin,
                    "-nostdin",
                    "-v",
                    "error",
                    "-y",
                    "-protocol_whitelist",
                    "file,pipe",
                    "-f",
                    "mov",
                    "-threads",
                    "2",
                    "-i",
                    str(root / "video.mp4"),
                    "-protocol_whitelist",
                    "file,pipe",
                    "-ss",
                    str(audio_offset_ms / 1000),
                    "-i",
                    str(root / "audio.wav"),
                    "-map",
                    "0:v:0",
                    "-map",
                    "1:a:0",
                    "-map_metadata",
                    "-1",
                    "-t",
                    str(duration_ms / 1000),
                    "-shortest",
                    "-vf",
                    f"setpts=(PTS-STARTPTS)*{factor:.8f},scale=640:640:force_original_aspect_ratio=decrease:force_divisible_by=2",
                    "-c:v",
                    "libx264",
                    "-preset",
                    "veryfast",
                    "-threads",
                    "2",
                    "-pix_fmt",
                    "yuv420p",
                    "-b:v",
                    "700k",
                    "-c:a",
                    "aac",
                    "-b:a",
                    "64k",
                    "-movflags",
                    "+faststart",
                    "-fs",
                    str(maximum + 1),
                    str(output),
                ],
                capture_output=True,
                timeout=60,
                check=True,
            )
            require(output.stat().st_size <= maximum, "MEDIA_TOO_LARGE", "合成录像超过文件大小限制", 413)
            return output.read_bytes()
    except OSError as exc:
        raise BusinessError(
            "MEDIA_PROCESSOR_UNAVAILABLE", "录像合成服务暂不可用，可稍后重试保存", 503
        ) from exc
    except (subprocess.SubprocessError, ValueError, TypeError) as exc:
        raise BusinessError("MEDIA_INVALID_FORMAT", "录像无法合成，请重试保存", 415) from exc
