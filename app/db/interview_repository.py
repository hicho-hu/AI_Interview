from sqlalchemy import select

from app.db.models import MediaAsset, Turn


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
