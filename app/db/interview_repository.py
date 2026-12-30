from sqlalchemy import and_, func, or_, select

from app.db.models import Interview, InterviewPlan, JobProfile, MediaAsset, Turn


def timeout_candidates(db, now, user_id=None, limit=200):
    from datetime import timedelta

    scope = [Interview.deleted_at.is_(None), or_(
        and_(Interview.status.in_(("IN_PROGRESS", "PAUSED")), Interview.started_at <= now - timedelta(hours=24)),
        and_(Interview.status == "IN_PROGRESS", Interview.started_at <= now - timedelta(minutes=15)),
    )]
    if user_id is not None:
        scope.append(Interview.user_id == user_id)
    return db.scalars(select(Interview).where(*scope).order_by(Interview.started_at)
                      .with_for_update(skip_locked=True).limit(limit)).all()


def question_history(db, user_id, current_id, job_title, limit=120):
    """Only the owner's visible interviews for the same target role contribute."""
    scope = (Interview.user_id == user_id, Interview.id != current_id,
             Interview.deleted_at.is_(None), JobProfile.job_title == job_title)
    questions = db.scalars(
        select(Turn.question_encrypted).join(Interview, Turn.interview_id == Interview.id)
        .join(JobProfile, Interview.job_profile_id == JobProfile.id).where(*scope)
        .order_by(Turn.created_at.desc(), Turn.id.desc()).limit(limit)
    ).all()
    count = db.scalar(select(func.count()).select_from(Interview).join(JobProfile)
                      .join(InterviewPlan).where(*scope))
    return questions, count or 0


def closing_audio(db, interview_id, user_id):
    from app.core.security import utcnow

    return db.scalar(
        select(MediaAsset).where(
            MediaAsset.interview_id == interview_id,
            MediaAsset.user_id == user_id,
            MediaAsset.media_type == "TTS",
            MediaAsset.turn_id.is_(None),
            MediaAsset.status == "READY",
            MediaAsset.expires_at > utcnow(),
            MediaAsset.deleted_at.is_(None),
            MediaAsset.filename.in_((f"closing-{interview_id}.mp3", f"closing-{interview_id}.wav")),
        ).order_by(MediaAsset.created_at.desc()).limit(1)
    )


def closing_interview(db, interview_id, user_id, *, lock=False):
    stmt = select(Interview).where(
        Interview.id == interview_id, Interview.user_id == user_id, Interview.deleted_at.is_(None)
    )
    if lock:
        stmt = stmt.with_for_update().execution_options(populate_existing=True)
    return db.scalar(stmt)


def completed_previous_turn(db, interview_id, current_turn_no, previous_id):
    return db.scalar(select(Turn).where(Turn.id == previous_id, Turn.interview_id == interview_id,
                                       Turn.turn_no == current_turn_no - 1, Turn.status == "COMPLETED"))
