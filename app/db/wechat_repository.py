"""WeChat identity, pending login and registration queries."""

import secrets

from sqlalchemy import func, or_, select, update
from sqlalchemy.exc import IntegrityError

from app.db.models import User
from app.db.wechat_models import WeChatIdentity, WeChatLoginRequest


def request_by(db, lock=False, **values):
    statement = select(WeChatLoginRequest).filter_by(**values)
    return db.scalar(statement.with_for_update() if lock else statement)


def identity(db, identity_id, lock=False):
    statement = select(WeChatIdentity).where(WeChatIdentity.id == identity_id)
    return db.scalar(statement.with_for_update() if lock else statement)


def identity_for_subject(db, subject_hash, app_id, legacy_hash):
    row = db.scalar(select(WeChatIdentity).where(WeChatIdentity.subject_hash == subject_hash).with_for_update())
    if row:
        return row
    legacy = db.scalar(select(User).where(User.openid_hash == legacy_hash))
    try:
        with db.begin_nested():
            row = WeChatIdentity(subject_hash=subject_hash, app_id=app_id, user_id=legacy.id if legacy else None)
            db.add(row)
            db.flush()
        return row
    except IntegrityError:
        return db.scalar(select(WeChatIdentity).where(WeChatIdentity.subject_hash == subject_hash).with_for_update())


def binding_view(db, uid, app_id):
    bound = db.scalar(select(WeChatIdentity.id).where(
        WeChatIdentity.user_id == uid, WeChatIdentity.app_id == app_id).limit(1)) is not None
    return {"bound": bound, "display_name": "已绑定微信账号" if bound else "未绑定微信账号"}


def bind_owner(db, identity_id, uid):
    # Compare-and-set protects ownership even on the optional SQLite backend.
    return db.execute(update(WeChatIdentity).where(
        WeChatIdentity.id == identity_id,
        or_(WeChatIdentity.user_id.is_(None), WeChatIdentity.user_id == uid),
    ).values(user_id=uid)).rowcount


def attempts(db, ip_hash, since):
    return db.scalar(select(func.count()).select_from(WeChatLoginRequest).where(
        WeChatLoginRequest.ip_hash == ip_hash, WeChatLoginRequest.created_at >= since))


def scrub_user(db, user_id):
    request_ids = []
    rows = db.scalars(select(WeChatIdentity).where(WeChatIdentity.user_id == user_id).with_for_update()).all()
    for row in rows:
        for request in db.scalars(select(WeChatLoginRequest).where(WeChatLoginRequest.identity_id == row.id)):
            request_ids.append(request.id)
            request.ticket_hash = request.ip_hash = request.result_encrypted = None
            request.request_hash, request.request_key_hash = secrets.token_hex(32), secrets.token_hex(32)
            request.status, request.error_code = "FAILED", "AUTH_ACCOUNT_DISABLED"
        row.subject_hash, row.user_id = secrets.token_hex(32), None
    return request_ids
