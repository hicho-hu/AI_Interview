from sqlalchemy import func, select

from app.db.models import Base


def table():
    return Base.metadata.tables["experience_feedback"]


def find(db, uid, field, resource):
    feedback = table()
    return db.execute(select(feedback).where(feedback.c.user_id == uid, feedback.c[field] == resource)).mappings().first()


def listing(db, page, size, uid=None):
    feedback = table()
    conditions = [feedback.c.user_id == uid] if uid is not None else []
    total = db.scalar(select(func.count()).select_from(feedback).where(*conditions))
    rows = db.execute(select(feedback).where(*conditions).order_by(feedback.c.updated_at.desc()).offset((page-1)*size).limit(size)).mappings().all()
    return rows, total
