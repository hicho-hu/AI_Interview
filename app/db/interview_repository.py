from sqlalchemy import func, select

from app.db.models import Interview, InterviewPlan, JobProfile, MediaAsset, Turn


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
    return db.scalar(
        select(MediaAsset).where(
            MediaAsset.interview_id == interview_id,
            MediaAsset.user_id == user_id,
            MediaAsset.media_type == "TTS",
            MediaAsset.turn_id.is_(None),
            MediaAsset.filename.in_((f"closing-{interview_id}.mp3", f"closing-{interview_id}.wav")),
        )
    )


def completed_previous_turn(db, interview_id, current_turn_no, previous_id):
    return db.scalar(select(Turn).where(Turn.id == previous_id, Turn.interview_id == interview_id,
                                       Turn.turn_no == current_turn_no - 1, Turn.status == "COMPLETED"))
