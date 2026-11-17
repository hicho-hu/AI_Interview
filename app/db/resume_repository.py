from sqlalchemy import select, update
from sqlalchemy.orm import defer

from app.core.filenames import normalized_filename
from app.core.security import utcnow
from app.db.models import MediaAsset, ResumeAsset, User


def lock_resume_library(db, user_id):
    db.execute(update(User).where(User.id == user_id).values(updated_at=utcnow()))


def library_rows(db, user_id, name=None, unique=True, ready_only=False, active_only=False):
    statement = (
        select(ResumeAsset.id, MediaAsset.filename)
        .join(MediaAsset, ResumeAsset.asset_id == MediaAsset.id)
        .where(
            ResumeAsset.user_id == user_id,
            MediaAsset.user_id == user_id,
            ResumeAsset.parse_status != "DELETED",
            MediaAsset.status.notin_(("DELETED", "DELETING")),
        )
        .order_by(ResumeAsset.created_at.desc(), ResumeAsset.id.desc())
    )
    if ready_only:
        statement = statement.where(
            ResumeAsset.parse_status == "READY",
            MediaAsset.status == "READY",
            MediaAsset.expires_at > utcnow(),
        )
    elif active_only:
        statement = statement.where(MediaAsset.expires_at > utcnow())
    metadata = db.execute(statement).all()
    requested = normalized_filename(name) if name is not None else None
    ids, seen = [], set()
    for identifier, filename in metadata:
        key = normalized_filename(filename)
        if (not unique or key not in seen) and (requested is None or key == requested):
            ids.append(identifier)
            seen.add(key)
    return ids


def find_named_resume(db, user_id, name):
    ids = library_rows(db, user_id, name, active_only=True)
    return db.get(ResumeAsset, ids[0]) if ids else None


def resume_page(db, user_id, page, page_size, name=None):
    ids = library_rows(db, user_id, name, ready_only=True)
    selected = ids[(page - 1) * page_size : page * page_size]
    if not selected:
        return [], len(ids)
    rows = db.execute(
        select(ResumeAsset, MediaAsset)
        .options(defer(ResumeAsset.text_encrypted))
        .join(MediaAsset, ResumeAsset.asset_id == MediaAsset.id)
        .where(ResumeAsset.id.in_(selected))
    ).all()
    by_id = {resume.id: (resume, asset) for resume, asset in rows}
    return [by_id[identifier] for identifier in selected], len(ids)
