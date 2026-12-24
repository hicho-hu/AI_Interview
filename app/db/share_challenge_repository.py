from sqlalchemy import select

from app.core.errors import require
from app.db.share_repository import table as share_table


def table(name):
    require(name == "question_practice_sessions", "RESOURCE_NOT_FOUND", "会话不存在", 404)
    return share_table("share_challenges")


def owned_session(db, sid, uid, lock=False):
    t = table("question_practice_sessions")
    query = select(t).where(t.c.id == sid, t.c.user_id == uid)
    row = db.execute(query.with_for_update() if lock else query).mappings().first()
    require(row and row["status"] != "CANCELLED", "RESOURCE_NOT_FOUND", "挑战不存在", 404)
    return dict(row)
