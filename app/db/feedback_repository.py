"""Owner queries and bounded admin feedback searches; text remains encrypted at rest."""

from sqlalchemy import func, or_, select

from app.db.models import Feedback, User
from app.db.repository import page_query
from app.db.user_repository import numeric_uid


def lock_owner(db, uid):
    return db.scalar(select(User).where(User.id == uid).with_for_update())


def create(db, **values):
    row = Feedback(**values)
    db.add(row)
    db.flush()
    return row


def submission(db, digest, current=False):
    query = select(Feedback).where(Feedback.submission_key_hash == digest)
    return db.scalar(query.with_for_update() if current else query)


def recent_count(db, since, uid=None, ip_hash=None):
    subject = Feedback.user_id == uid if uid else Feedback.ip_hash == ip_hash
    return db.scalar(select(func.count()).select_from(Feedback).where(subject, Feedback.created_at >= since)) or 0


def owner_list(db, uid, page, page_size):
    return page_query(db, select(Feedback).where(Feedback.user_id == uid).order_by(Feedback.created_at.desc(), Feedback.id.desc()), page, page_size)


def admin_list(db, page, page_size, query="", status=None, category=None):
    conditions = [or_(Feedback.user_id.is_(None), User.status.notin_(["DELETED", "DELETING"]))]
    if query:
        number = numeric_uid(query)
        conditions.append(User.uid == number if number is not None else Feedback.id.contains(query, autoescape=True))
    if category:
        conditions.append(Feedback.category == category)
    base = select(Feedback).outerjoin(User, User.id == Feedback.user_id).where(*conditions)
    grouped = db.execute(select(Feedback.status, func.count()).outerjoin(User, User.id == Feedback.user_id)
                         .where(*conditions).group_by(Feedback.status)).all()
    counts = dict(grouped)
    if status:
        base = base.where(Feedback.status.in_(["OPEN", "IN_REVIEW"]) if status == "OPEN" else Feedback.status == status)
    rows, total = page_query(db, base.order_by(Feedback.created_at.desc(), Feedback.id.desc()), page, page_size)
    owners = {row.id: row for row in db.scalars(select(User).where(User.id.in_({r.user_id for r in rows})))} if rows else {}
    summary = {"OPEN": counts.get("OPEN", 0) + counts.get("IN_REVIEW", 0), "RESOLVED": counts.get("RESOLVED", 0), "REJECTED": counts.get("REJECTED", 0)}
    return rows, total, owners, {"ALL": sum(counts.values()), **summary}


def detail(db, identity, lock=False):
    query = select(Feedback).outerjoin(User, Feedback.user_id == User.id).where(Feedback.id == identity, or_(Feedback.user_id.is_(None), User.status.notin_(["DELETED", "DELETING"])))
    return db.scalar(query.with_for_update() if lock else query)


def owner(db, uid):
    return db.get(User, uid) if uid else None
