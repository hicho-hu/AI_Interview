from datetime import timedelta

from sqlalchemy import delete, func, select

from app.core.errors import require
from app.core.security import utcnow
from app.db.models import Base, Interview, Order, Report, Turn


def table(name):
    return Base.metadata.tables[name]


def insert(db, name, **values):
    db.execute(table(name).insert().values(**values))


def update(db, name, identifier, **values):
    t = table(name)
    db.execute(t.update().where(t.c.id == identifier).values(**values))


def turn(db, turn_id):
    return db.get(Turn, turn_id) if turn_id else None


def earlier_interview(db, uid, iid):
    return db.scalar(
        select(Interview.id)
        .where(Interview.user_id == uid, Interview.id != iid, Interview.started_at.is_not(None))
        .limit(1)
    )


def earlier_payment(db, uid, oid):
    return db.scalar(
        select(Order.id).where(Order.user_id == uid, Order.id != oid, Order.paid_at.is_not(None)).limit(1)
    )


def reply(db, share_id, visitor_hash):
    t = table("share_replies")
    return db.scalar(select(t.c.id).where(t.c.share_id == share_id, t.c.visitor_hash == visitor_hash))


def replies(db, share_id):
    t = table("share_replies")
    return (
        db.execute(select(t).where(t.c.share_id == share_id).order_by(t.c.created_at.desc()).limit(100))
        .mappings()
        .all()
    )


def admin_links(db, page, page_size):
    links, visits, conversions = (table(n) for n in ("share_links", "share_visits", "share_conversions"))
    rows = db.execute(
        select(links.c.id, links.c.user_id, links.c.scene, links.c.status, links.c.created_at)
        .order_by(links.c.created_at.desc())
        .offset((page - 1) * page_size)
        .limit(page_size)
    ).mappings()
    result = []
    for row in rows:
        counts = dict(
            db.execute(
                select(conversions.c.event, func.count())
                .where(conversions.c.share_id == row["id"])
                .group_by(conversions.c.event)
            ).all()
        )
        result.append(
            {
                **dict(row),
                "visitors": db.scalar(
                    select(func.count()).select_from(visits).where(visits.c.share_id == row["id"])
                ),
                "registrations": counts.get("REGISTER", 0),
                "first_interviews": counts.get("FIRST_INTERVIEW", 0),
                "payers": counts.get("FIRST_PAYMENT", 0),
            }
        )
    return {
        "items": result,
        "total": db.scalar(select(func.count()).select_from(links)),
        "page": page,
        "page_size": page_size,
    }


def get_link(db, token, lock=False, available=True):
    t = table("share_links")
    query = select(t).where(t.c.token == token)
    row = db.execute(query.with_for_update() if lock else query).mappings().first()
    require(
        row and (not available or (row["status"] == "ACTIVE" and row["expires_at"] > utcnow())),
        "SHARE_UNAVAILABLE",
        "分享已过期或已撤回",
        404,
    )
    return dict(row)


def owned_link(db, token, uid, available=True):
    row = get_link(db, token, lock=True, available=available)
    require(row["user_id"] == uid, "RESOURCE_NOT_FOUND", "分享不存在", 404)
    return row


def unique_visit(db, share_id, visitor_hash):
    t = table("share_visits")
    return (
        db.execute(select(t).where(t.c.share_id == share_id, t.c.visitor_hash == visitor_hash))
        .mappings()
        .first()
    )


def visit(db, visit_id, visitor_hash):
    t = table("share_visits")
    return (
        db.execute(select(t).where(t.c.id == visit_id, t.c.visitor_hash == visitor_hash).with_for_update())
        .mappings()
        .first()
    )


def attribution(db, uid):
    visits, links = table("share_visits"), table("share_links")
    return db.execute(
        select(visits.c.share_id)
        .join(links, links.c.id == visits.c.share_id)
        .where(
            visits.c.user_id == uid,
            links.c.user_id != uid,
            visits.c.created_at >= utcnow() - timedelta(days=7),
        )
        .order_by(visits.c.created_at, visits.c.id)
        .limit(1)
    ).scalar()


def conversion_exists(db, uid, event):
    t = table("share_conversions")
    return db.scalar(select(t.c.id).where(t.c.user_id == uid, t.c.event == event))


def report(db, iid):
    return db.scalar(
        select(Report).where(Report.interview_id == iid).order_by(Report.report_version.desc()).limit(1)
    )


def growth(db, uid):
    rows = db.scalars(
        select(Interview)
        .where(Interview.user_id == uid, Interview.status == "COMPLETED", Interview.deleted_at.is_(None))
        .order_by(Interview.ended_at)
    ).all()
    ids = [row.id for row in rows]
    answers = (
        db.scalar(
            select(func.count())
            .select_from(Turn)
            .where(Turn.interview_id.in_(ids), Turn.status == "COMPLETED")
        )
        if ids
        else 0
    )
    dates = sorted({row.ended_at.date() for row in rows if row.ended_at})
    streak = 0
    cursor = utcnow().date()
    if dates and dates[-1] == cursor - timedelta(days=1):
        cursor -= timedelta(days=1)
    date_set = set(dates)
    while cursor in date_set:
        streak += 1
        cursor -= timedelta(days=1)
    scores = [report(db, row.id) for row in rows]
    scores = [r.overall_score for r in scores if r and r.overall_score is not None]
    return {
        "interviews": len(rows),
        "answers": answers,
        "streak": streak,
        "first_score": scores[0] if scores else None,
        "latest_score": scores[-1] if scores else None,
    }


def challenge_count(db, uid):
    t = table("share_challenges")
    return (
        db.scalar(
            select(func.count(func.distinct(t.c.question_hash))).where(
                t.c.user_id == uid, t.c.status != "CANCELLED"
            )
        )
        or 0
    )


def challenged(db, uid, digest):
    t = table("share_challenges")
    return (
        db.execute(
            select(t)
            .where(t.c.user_id == uid, t.c.question_hash == digest, t.c.status != "CANCELLED")
            .order_by(t.c.created_at.desc())
            .limit(1)
        )
        .mappings()
        .first()
    )


def stats(db):
    links, visits, conversions = (table(n) for n in ("share_links", "share_visits", "share_conversions"))
    output = []
    for scene in ("INVITE", "REPORT", "CHALLENGE", "BANK", "ACHIEVEMENT", "HELP"):
        ids = select(links.c.id).where(links.c.scene == scene)
        counts = dict(
            db.execute(
                select(conversions.c.event, func.count())
                .where(conversions.c.share_id.in_(ids))
                .group_by(conversions.c.event)
            ).all()
        )
        output.append(
            {
                "scene": scene,
                "created": db.scalar(select(func.count()).select_from(links).where(links.c.scene == scene)),
                "visitors": db.scalar(
                    select(func.count(func.distinct(visits.c.visitor_hash))).where(visits.c.share_id.in_(ids))
                ),
                "registrations": counts.get("REGISTER", 0),
                "first_interviews": counts.get("FIRST_INTERVIEW", 0),
                "payers": counts.get("FIRST_PAYMENT", 0),
            }
        )
    return output


def erase(db, uid, iid=None):
    links, visits, conversions, challenges, replies = (
        table(n)
        for n in ("share_links", "share_visits", "share_conversions", "share_challenges", "share_replies")
    )
    scope = (links.c.user_id == uid) & ((links.c.source_id == iid) if iid else True)
    ids = [row[0] for row in db.execute(select(links.c.id).where(scope))]
    if ids:
        db.execute(delete(replies).where(replies.c.share_id.in_(ids)))
        db.execute(
            links.update()
            .where(links.c.id.in_(ids))
            .values(status="REVOKED", snapshot_encrypted="", updated_at=utcnow())
        )
    if not iid:
        db.execute(delete(conversions).where(conversions.c.user_id == uid))
        db.execute(visits.update().where(visits.c.user_id == uid).values(user_id=None))
        db.execute(
            challenges.update()
            .where(challenges.c.user_id == uid)
            .values(status="CANCELLED", content_encrypted="", report_encrypted=None, updated_at=utcnow())
        )
