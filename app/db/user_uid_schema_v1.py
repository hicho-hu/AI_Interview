"""Frozen numeric user UID schema for revision f5a9d2c71304."""

import sqlalchemy as sa

from app.db.types import MYSQL_TABLE_OPTIONS

FIRST_USER_UID = 10_000_000
UID_SEQUENCE_NAME = "users"
UID_INDEX = "ux_users_uid"
UID_COMMENT = "公开用户编号：从10000000开始按分配顺序递增，唯一且不复用；内部关联仍使用users.id"


def uid_column(nullable=False, **kwargs):
    return sa.Column("uid", sa.BigInteger(), nullable=nullable, comment=UID_COMMENT, **kwargs)


def sequence_table(metadata):
    return sa.Table(
        "user_uid_sequences",
        metadata,
        sa.Column(
            "name",
            sa.String(32),
            primary_key=True,
            comment="编号序列名称；users=公开用户UID序列",
        ),
        sa.Column(
            "next_uid",
            sa.BigInteger(),
            nullable=False,
            comment="下一次分配的公开用户UID，初始10000000；与用户创建在同一事务中递增",
        ),
        comment="公开用户UID分配序列；数据库行锁保证多进程并发注册不重复，不依赖Redis",
        **MYSQL_TABLE_OPTIONS,
    )


def backfill_statement(dialect):
    ranked = "SELECT id, 9999999 + ROW_NUMBER() OVER (ORDER BY created_at, id) AS assigned_uid FROM users"
    if dialect == "mysql":
        return (
            f"UPDATE users AS u INNER JOIN ({ranked}) AS numbered ON u.id = numbered.id "
            "SET u.uid = numbered.assigned_uid WHERE u.uid IS NULL"
        )
    return (
        f"WITH numbered AS ({ranked}) "
        "UPDATE users SET uid = (SELECT assigned_uid FROM numbered WHERE numbered.id = users.id) "
        "WHERE uid IS NULL"
    )


def seed_statement():
    return (
        "INSERT INTO user_uid_sequences (name, next_uid) "
        "SELECT 'users', COALESCE(MAX(uid) + 1, 10000000) FROM users "
        "HAVING NOT EXISTS (SELECT 1 FROM user_uid_sequences WHERE name = 'users')"
    )
