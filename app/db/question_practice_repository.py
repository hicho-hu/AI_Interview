"""Owner-scoped persistence for VIP and company question practice."""

from sqlalchemy import func, select, update

from app.core.errors import require
from app.core.security import utcnow
from app.db import question_bank_repository as catalog
from app.db.models import Base, User


def table(name):
    return Base.metadata.tables[name]


def lock_owner(db, uid):
    db.execute(update(User).where(User.id == uid).values(updated_at=utcnow()))
    return db.scalar(select(User).where(User.id == uid).with_for_update())


def owned_session(db, sid, uid, lock=False):
    sessions = table("question_practice_sessions")
    if lock:
        db.execute(
            sessions.update()
            .where(sessions.c.id == sid, sessions.c.user_id == uid)
            .values(updated_at=utcnow())
        )
    query = select(sessions).where(sessions.c.id == sid, sessions.c.user_id == uid)
    row = db.execute(query.with_for_update() if lock else query).mappings().first()
    require(row, "RESOURCE_NOT_FOUND", "练习记录不存在", 404)
    return dict(row)


def eligible_question(db, qid, company_id, position_code=""):
    questions, sources, companies, links = (
        table(n)
        for n in ("question_items", "question_sources", "interview_companies", "question_company_links")
    )
    return (
        db.execute(
            select(questions)
            .join(sources, sources.c.id == questions.c.source_id)
            .join(links, links.c.question_id == questions.c.id)
            .join(companies, companies.c.id == links.c.company_id)
            .where(
                questions.c.id == qid,
                companies.c.id == company_id,
                companies.c.status == "ACTIVE",
                questions.c.status == "ACTIVE",
                questions.c.review_status == "APPROVED",
                questions.c.commercial_allowed.is_(True),
                links.c.association_type != "UNVERIFIED",
                sources.c.permission_status.in_(["AUTHORIZED", "OPEN_LICENSE"]),
                sources.c.commercial_allowed.is_(True),
                *(
                    [questions.c.id.in_(catalog.position_filter([position_code, "GENERAL"]))]
                    if position_code
                    else []
                ),
            )
        )
        .mappings()
        .first()
    )


def unlocked_ids(db, uid):
    unlocks = table("question_unlocks")
    return set(db.scalars(select(unlocks.c.question_id).where(unlocks.c.user_id == uid)))


def trial_window(db, position_code, limit):
    companies = catalog.companies(db, public=True, position_code=position_code)
    first = next((company for company in companies if company["question_count"]), None)
    if not first or limit <= 0:
        return first["id"] if first else None, set()
    questions = catalog.public_company_questions(db, first["id"], position_code, 1, limit)
    return first["id"], {question["id"] for question in questions["items"]}


def reward_total(db, uid):
    rewards = table("question_unlock_rewards")
    return int(
        db.scalar(select(func.coalesce(func.sum(rewards.c.quantity), 0)).where(rewards.c.user_id == uid))
    )


def history(db, uid, page, size):
    sessions = table("question_practice_sessions")
    conditions = (sessions.c.user_id == uid, sessions.c.status != "CANCELLED")
    total = db.scalar(select(func.count()).select_from(sessions).where(*conditions))
    rows = (
        db.execute(
            select(sessions)
            .where(*conditions)
            .order_by(sessions.c.created_at.desc())
            .offset((page - 1) * size)
            .limit(size)
        )
        .mappings()
        .all()
    )
    return rows, total


def cached_question_audio(db, uid, asset_id):
    from app.core.security import utcnow
    from app.db.models import MediaAsset

    if not asset_id:
        return None
    return db.scalar(select(MediaAsset).where(
        MediaAsset.id == asset_id, MediaAsset.user_id == uid, MediaAsset.media_type == "TTS",
        MediaAsset.status == "READY", MediaAsset.expires_at > utcnow(), MediaAsset.deleted_at.is_(None)))


def cached_closing_audio(db, uid, sid):
    from app.core.security import utcnow
    from app.db.models import MediaAsset

    return db.scalar(select(MediaAsset).where(
        MediaAsset.practice_session_id == sid, MediaAsset.user_id == uid, MediaAsset.media_type == "TTS",
        MediaAsset.filename.in_((f"practice-closing-{sid}.mp3", f"practice-closing-{sid}.wav")),
        MediaAsset.status == "READY", MediaAsset.expires_at > utcnow(), MediaAsset.deleted_at.is_(None)
    ).order_by(MediaAsset.created_at.desc()).limit(1))
