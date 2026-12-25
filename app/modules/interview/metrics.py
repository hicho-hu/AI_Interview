import math
import time

from app.core.errors import require
from app.db import realtime_repository as repo
from app.modules.interview.service import InterviewService
from app.modules.shared import Service


def percentile(values, fraction):
    if not values:
        return None
    ordered = sorted(values)
    return ordered[max(0, math.ceil(len(ordered) * fraction) - 1)]


class RealtimeMetricsService(Service):
    def record(self, interview_id, batch):
        InterviewService(self.rt, self.db, self.uid, self.rid).get(interview_id)
        require(self.rt.cache.hit(f"realtime-metrics:{self.uid}:{int(time.time() // 60)}", 60),
                "RATE_LIMITED", "质量采样上报过于频繁", 429)
        # Serialize duplicate batches for this owner without changing interview state.
        require(repo.lock_owner(self.db, self.uid), "AUTH_UNAUTHORIZED", "账号不可用", 401)
        accepted = 0
        for sample in batch.samples:
            require(repo.turn_belongs(self.db, interview_id, sample.turn_id),
                    "RESOURCE_NOT_FOUND", "轮次不存在", 404)
            accepted += repo.add_once(self.db, self.uid, interview_id, sample.model_dump())
        return {"accepted": accepted}


def summary(db, start, end):
    rows = repo.recent(db, start, end)
    switches = [r for r in rows if r["event"] == "TURN_SWITCH" and r["outcome"] == "OK" and r["duration_ms"] is not None]
    values = [r["duration_ms"] for r in switches]
    labels = [r for r in rows if r["event"] == "BOUNDARY_FEEDBACK" and r["outcome"] in ("OK", "INCORRECT")]
    return {
        "samples": len(rows), "switch_samples": len(values),
        "switch_p50_ms": percentile(values, 0.5), "switch_p95_ms": percentile(values, 0.95),
        "switch_p99_ms": percentile(values, 0.99),
        "timeouts": sum(r["outcome"] == "TIMEOUT" for r in rows),
        "playback_stalls": sum(r["event"] == "PLAYBACK_STALL" for r in rows),
        "video_degraded": sum(r["event"] == "VIDEO_DEGRADED" for r in rows),
        "labelled_boundaries": len(labels),
        "boundary_accuracy_percent": round(sum(r["outcome"] == "OK" for r in labels) / len(labels) * 100, 1) if labels else None,
        "targets": {"switch_p50_ms": 2000, "switch_p95_ms": 3500, "boundary_accuracy_percent": 95},
        "definition": "延迟由客户端测量，从本轮最后有效发声到下一问开始播放；按最近20000条采样统计。判停准确率仅统计用户明确标注的样本，不用静音时长或打断次数推算。",
        "client_reported": True,
    }
