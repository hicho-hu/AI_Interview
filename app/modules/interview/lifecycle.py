"""A started interview has one absolute lifetime, unaffected by pauses."""

from datetime import timedelta, timezone

from app.core.security import utcnow

LIFETIME = timedelta(hours=24)
LIFETIME_EXPIRED = "INTERVIEW_LIFETIME_EXPIRED"


def deadline(row):
    if not row.started_at:
        return None
    started = row.started_at
    if started.tzinfo is None:
        started = started.replace(tzinfo=timezone.utc)
    return started + LIFETIME


def due(row, now=None):
    end = deadline(row)
    return row.status in ("IN_PROGRESS", "PAUSED") and end is not None and (now or utcnow()) >= end


def fields(row):
    end = deadline(row)
    return {
        "lifecycle_expires_at": end.isoformat() if end else None,
        "lifecycle_remaining_seconds": max(0, int((end - utcnow()).total_seconds())) if end else None,
        "lifecycle_expired": row.failure_code == LIFETIME_EXPIRED,
    }
