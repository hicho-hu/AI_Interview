"""Qwen realtime TTS; PCM chunks play immediately and are archived as one WAV."""

import base64
import io
import json
import time
import uuid
import wave
from contextlib import suppress
from urllib.parse import urlencode, urlsplit, urlunsplit

from websocket import WebSocketException, create_connection

from app.core.errors import BusinessError, require
from app.providers.live import audio_turn, live_sink


class QwenRealtimeTTS:
    def __init__(self, settings):
        self.settings = settings

    def synthesize(self, text):
        s, socket, chunks = self.settings, None, []
        parsed = urlsplit(s.dashscope_websocket_url)
        url = urlunsplit((parsed.scheme, parsed.netloc, "/api-ws/v1/realtime", urlencode({"model": s.tts_model}), ""))
        sink = live_sink.get()
        started = time.monotonic()
        try:
            socket = create_connection(url, header={"Authorization": f"Bearer {s.provider_api_key}"},
                                       timeout=min(8, s.provider_timeout_seconds), enable_multithread=True)

            def send(kind, **values):
                socket.send(json.dumps({"type": kind, "event_id": str(uuid.uuid4()), **values}, ensure_ascii=False))

            send("session.update", session={"voice": s.tts_voice, "mode": "commit",
                                             "response_format": "pcm", "sample_rate": 24000})
            sent, finished = False, False
            while time.monotonic() - started < min(45, s.provider_timeout_seconds):
                raw = socket.recv()
                require(isinstance(raw, str) and len(raw) < 2_000_000,
                        "AI_OUTPUT_INVALID", "实时语音响应无效", 502)
                event = json.loads(raw)
                kind = event.get("type")
                require(kind != "error", "AI_PROVIDER_REJECTED", "实时语音合成配置或请求无效", 502)
                if kind == "session.updated" and not sent:
                    sent = True
                    if sink:
                        sink({"type": "audio_reset", "turn_id": audio_turn.get()})
                    send("input_text_buffer.append", text=text)
                    send("input_text_buffer.commit")
                elif kind == "response.audio.delta":
                    chunk = base64.b64decode(event.get("delta", ""), validate=True)
                    require(chunk and len(chunk) % 2 == 0 and sum(map(len, chunks)) + len(chunk) <= 10 * 1024 * 1024,
                            "AI_OUTPUT_INVALID", "实时语音分片无效", 502)
                    chunks.append(chunk)
                    if sink:
                        sink({"type": "audio", "turn_id": audio_turn.get(), "sample_rate": 24000,
                              "pcm": base64.b64encode(chunk).decode()})
                elif kind == "response.audio.done":
                    finished = True
                    send("session.finish")
                    break
            require(finished and chunks, "AI_PROVIDER_BUSY", "实时语音未完整生成", 503)
        except (WebSocketException, OSError) as exc:
            raise BusinessError("AI_PROVIDER_BUSY", "实时语音连接中断或超时", 503) from exc
        except (ValueError, TypeError) as exc:
            raise BusinessError("AI_OUTPUT_INVALID", "实时语音响应格式无效", 502) from exc
        finally:
            if socket:
                with suppress(OSError, WebSocketException):
                    socket.close()
        target = io.BytesIO()
        with wave.open(target, "wb") as audio:
            audio.setnchannels(1)
            audio.setsampwidth(2)
            audio.setframerate(24000)
            audio.writeframes(b"".join(chunks))
        return {"data": {"audio_base64": base64.b64encode(target.getvalue()).decode(), "mime_type": "audio/wav"},
                "usage": {"cost_microunits": round(len(text) * s.tts_cost_per_thousand_chars / 1000),
                          "units": {"tts_characters": len(text), "tts_provider": "qwen-realtime",
                                    "cost_source": "configured_rate"}}}
