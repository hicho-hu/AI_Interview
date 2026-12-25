from sqlalchemy import delete, select

from app.db.models import Base, Turn, User


def lock_owner(db, user_id):
    return db.scalar(select(User).where(User.id == user_id).with_for_update())


def table():
    return Base.metadata.tables["interview_realtime_metrics"]


def turn_belongs(db, interview_id, turn_id):
    return not turn_id or db.scalar(select(Turn.id).where(Turn.id == turn_id, Turn.interview_id == interview_id)) is not None


def add_once(db, user_id, interview_id, sample):
    t = table()
    if db.scalar(select(t.c.id).where(t.c.user_id == user_id, t.c.sample_id == sample["sample_id"])):
        return False
    db.execute(t.insert().values(user_id=user_id, interview_id=interview_id, **sample))
    return True


def recent(db, start, end):
    t = table()
    return db.execute(select(t).where(t.c.created_at >= start, t.c.created_at < end)
                      .order_by(t.c.created_at.desc()).limit(20000)).mappings().all()


def erase(db, user_id, interview_id=None):
    t = table()
    query = delete(t).where(t.c.user_id == user_id)
    db.execute(query.where(t.c.interview_id == interview_id) if interview_id else query)
