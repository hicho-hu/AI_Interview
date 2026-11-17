"""Allocate public UIDs inside the user creation transaction; resolve user references."""

from sqlalchemy import MetaData, select, update

from app.db.user_uid_schema_v1 import FIRST_USER_UID, UID_SEQUENCE_NAME, sequence_table

_sequence = sequence_table(MetaData())


def allocate_user_uid(context):
    connection = context.connection
    # UPDATE holds the InnoDB row lock until the entire registration commits or rolls back.
    result = connection.execute(
        update(_sequence)
        .where(_sequence.c.name == UID_SEQUENCE_NAME)
        .values(next_uid=_sequence.c.next_uid + 1)
    )
    if result.rowcount != 1:
        raise RuntimeError("用户UID序列未初始化，请先运行 Alembic 迁移")
    return connection.scalar(select(_sequence.c.next_uid).where(_sequence.c.name == UID_SEQUENCE_NAME)) - 1


def numeric_uid(value):
    value = str(value)
    if value.isascii() and value.isdigit() and len(value) <= 19:
        number = int(value)
        if FIRST_USER_UID <= number <= 9_223_372_036_854_775_807 and str(number) == value:
            return number
    return None


def allocate_user_id(context):
    return str(allocate_user_uid(context))


def copy_user_id(context):
    return int(context.get_current_parameters()["id"])


def find_user(db, identifier):
    from app.db.models import User

    number = numeric_uid(identifier)
    if number is not None:
        return db.get(User, str(number))
    # Keep previously issued internal links and tokens valid during the UI rollout.
    aliases = User.metadata.tables["user_id_aliases"]
    current_id = db.scalar(select(aliases.c.user_id).where(aliases.c.legacy_id == identifier))
    return db.get(User, current_id) if current_id else None


def storage_owner_key(db, user_id):
    from app.db.models import Base

    aliases = Base.metadata.tables["user_id_aliases"]
    return db.scalar(select(aliases.c.legacy_id).where(aliases.c.user_id == user_id)) or user_id


def upload_storage_owner(db, user_id, object_key):
    from app.core.errors import require

    parts = object_key.split("/")
    candidate = parts[2] if len(parts) >= 5 and parts[:2] == ["ai-interview", "user"] else ""
    owner = find_user(db, candidate) if candidate else None
    require(owner and owner.id == user_id, "MEDIA_INVALID_KEY", "上传对象不属于当前用户", 403)
    return candidate


def canonical_cached_response(db, result, user_resource=False):
    if not isinstance(result, dict):
        return result
    result = dict(result)
    for key in ("user_id", "id") if user_resource else ("user_id",):
        identifier = result.get(key)
        if identifier and numeric_uid(identifier) is None:
            user = find_user(db, identifier)
            if user:
                result[key] = user.id
                result["uid" if key == "id" else "user_uid"] = str(user.uid)
    return result


def public_user_uids(db, user_ids):
    from app.db.models import Base, User

    ids = set(user_ids)
    if not ids:
        return {}
    current = {str(number) for value in ids if (number := numeric_uid(value)) is not None}
    result = (
        {key: str(uid) for key, uid in db.execute(select(User.id, User.uid).where(User.id.in_(current)))}
        if current
        else {}
    )
    legacy = ids - current
    if legacy:
        aliases = Base.metadata.tables["user_id_aliases"]
        result.update(
            {
                old: str(uid)
                for old, uid in db.execute(
                    select(aliases.c.legacy_id, User.uid)
                    .join(User, aliases.c.user_id == User.id)
                    .where(aliases.c.legacy_id.in_(legacy))
                )
            }
        )
    return result
