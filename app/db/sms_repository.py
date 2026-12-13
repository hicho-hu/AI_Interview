from sqlalchemy import func, select

from app.db.admin_models import AdminAudit
from app.db.growth_models import UserAccount
from app.db.models import User
from app.db.repository import page_query
from app.db.sms_models import SMSChallenge, SMSChannel, SMSTemplateConfig


def channel(db, lock=False):
    statement = select(SMSChannel).where(SMSChannel.id == "default").execution_options(populate_existing=True)
    return db.scalar(statement.with_for_update() if lock else statement)


def configurations(db, history=False):
    rows = db.scalars(select(SMSTemplateConfig).order_by(SMSTemplateConfig.purpose, SMSTemplateConfig.version.desc())).all()
    if history:
        return rows
    result = {}
    for row in rows:
        result.setdefault(row.purpose, row)
    return list(result.values())


def configuration(db, purpose):
    return db.scalar(select(SMSTemplateConfig).where(SMSTemplateConfig.purpose == purpose)
                     .order_by(SMSTemplateConfig.version.desc()).limit(1))


def phone_account(db, digest, lock=False):
    statement = select(UserAccount).where(UserAccount.login_phone_hash == digest).execution_options(populate_existing=True)
    return db.scalar(statement.with_for_update() if lock else statement)


def user_account(db, uid, lock=False):
    statement = select(UserAccount).where(UserAccount.user_id == uid).execution_options(populate_existing=True)
    return db.scalar(statement.with_for_update() if lock else statement)


def user(db, uid, lock=False):
    statement = select(User).where(User.id == uid).execution_options(populate_existing=True)
    return db.scalar(statement.with_for_update() if lock else statement)


def challenge_by_key(db, digest):
    return db.scalar(select(SMSChallenge).where(SMSChallenge.request_key_hash == digest))


def challenge(db, identity, lock=False):
    statement = select(SMSChallenge).where(SMSChallenge.id == identity).execution_options(populate_existing=True)
    return db.scalar(statement.with_for_update() if lock else statement)


def count_sends(db, since, **conditions):
    return db.scalar(select(func.count()).select_from(SMSChallenge).where(
        SMSChallenge.created_at >= since, *(getattr(SMSChallenge, key) == value for key, value in conditions.items())))


def supersede(db, digest, purpose, uid, role, now):
    from sqlalchemy import update

    db.execute(update(SMSChallenge).where(
        SMSChallenge.phone_hash == digest, SMSChallenge.purpose == purpose,
        SMSChallenge.user_id == uid, SMSChallenge.phone_role == role,
        SMSChallenge.status.in_(("SENDING", "SENT", "UNKNOWN")),
    ).values(status="SUPERSEDED", expires_at=now, result_encrypted=None))


def records(db, page, page_size):
    return page_query(db, select(SMSChallenge).order_by(SMSChallenge.created_at.desc()), page, page_size)


def audits(db, page, page_size):
    return page_query(db, select(AdminAudit).where(AdminAudit.action.like("SMS_%"))
                      .order_by(AdminAudit.created_at.desc()), page, page_size)
