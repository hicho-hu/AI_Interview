"""Decode the complete recording and yield bounded, independently readable ASR input."""

import io
import subprocess
import tempfile
import wave
from pathlib import Path

from app.core.errors import BusinessError, require
from app.core.media_limits import ASR_CHUNK_SECONDS, RECORDING_MAX_MS


def wav_chunks(audio, mime_type, *, ffmpeg_bin="ffmpeg"):
    if mime_type not in ("audio/wav", "audio/x-wav"):
        try:
            with tempfile.TemporaryDirectory(prefix="answer-audio-") as folder:
                source, target = Path(folder) / "source", Path(folder) / "answer.wav"
                source.write_bytes(audio)
                subprocess.run(
                    [ffmpeg_bin, "-nostdin", "-v", "error", "-protocol_whitelist", "file,pipe",
                     "-i", str(source), "-vn", "-ac", "1", "-ar", "16000", "-c:a", "pcm_s16le",
                     str(target)],
                    check=True, timeout=180, capture_output=True,
                )
                audio = target.read_bytes()
        except (OSError, subprocess.SubprocessError) as exc:
            raise BusinessError("MEDIA_PROCESSOR_UNAVAILABLE", "音轨提取失败，请稍后重试", 503) from exc
    try:
        with wave.open(io.BytesIO(audio), "rb") as source:
            rate, frames = source.getframerate(), source.getnframes()
            require(rate > 0 and 0 < frames * 1000 / rate <= RECORDING_MAX_MS,
                    "MEDIA_TOO_LONG", "录音时长无效或超过本场面试可用时长")
            count = rate * ASR_CHUNK_SECONDS
            if frames <= count:
                yield audio  # Preserve the existing short-recording wire format.
                return
            while pcm := source.readframes(count):
                chunk = io.BytesIO()
                with wave.open(chunk, "wb") as output:
                    output.setparams((source.getnchannels(), source.getsampwidth(), rate, 0, "NONE", "not compressed"))
                    output.writeframes(pcm)
                yield chunk.getvalue()
    except (wave.Error, EOFError, ZeroDivisionError) as exc:
        raise BusinessError("MEDIA_INVALID_FORMAT", "无法读取完整回答音轨", 415) from exc
