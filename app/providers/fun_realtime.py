"""Fun-ASR duplex protocol normalized to the existing live-caption adapter."""

import base64
import json
import uuid

from websocket import create_connection


class FunASRSocket:
    def __init__(self, settings, url, language):
        self.task_id = str(uuid.uuid4())
        self.socket = create_connection(url, header={"Authorization": f"Bearer {settings.provider_api_key}"},
                                        timeout=10, enable_multithread=True)
        self.socket.send(json.dumps({
            "header": {"action": "run-task", "task_id": self.task_id, "streaming": "duplex"},
            "payload": {"task_group": "audio", "task": "asr", "function": "recognition",
                        "model": settings.realtime_asr_model,
                        "parameters": {"format": "pcm", "sample_rate": 16000,
                                       "language_hints": [language.split("-")[0]],
                                       "max_sentence_silence": 500, "heartbeat": True}, "input": {}},
        }))

    def send(self, message):
        event = json.loads(message)
        if event["type"] == "input_audio_buffer.append":
            self.socket.send_binary(base64.b64decode(event["audio"], validate=True))
        elif event["type"] == "session.finish":
            self.socket.send(json.dumps({"header": {"action": "finish-task", "task_id": self.task_id,
                                                   "streaming": "duplex"}, "payload": {"input": {}}}))

    def recv(self):
        while True:
            raw = self.socket.recv()
            if not isinstance(raw, str) or len(raw) > 200000:
                raise ValueError("Invalid Fun-ASR envelope")
            event = json.loads(raw)
            header = event.get("header", {})
            if header.get("task_id") != self.task_id:
                raise ValueError("Unexpected Fun-ASR task")
            kind = header.get("event")
            if kind == "task-started":
                return json.dumps({"type": "session.updated"})
            if kind == "task-finished":
                return json.dumps({"type": "session.finished"})
            if kind == "task-failed":
                return json.dumps({"type": "error"})
            if kind != "result-generated":
                continue
            sentence = event.get("payload", {}).get("output", {}).get("sentence", {})
            if sentence.get("heartbeat"):
                continue
            final = sentence.get("sentence_end") is True
            return json.dumps({
                "type": "conversation.item.input_audio_transcription." + ("completed" if final else "text"),
                "item_id": str(sentence.get("sentence_id", sentence.get("begin_time", "current"))),
                "transcript" if final else "text": sentence.get("text", ""),
            }, ensure_ascii=False)

    def close(self):
        self.socket.close()
