"""Frozen BIGINT user primary/foreign key schema for revision g6b0e3d82415."""

import sqlalchemy as sa

from app.db.schema_docs_v1 import COLUMN_DOCS
from app.db.types import MYSQL_TABLE_OPTIONS, UserId

ID_COMMENT = "用户数字主键：从10000000开始递增，与users.uid一致；关联业务表的用户归属"
UID_COMMENT = "用户数字编号：与users.id相同，从10000000开始递增，唯一且不复用"
CHECK_NAME = "ck_users_id_matches_uid"
ALIAS_FK = "fk_user_id_aliases_user_id_users"
# Historical comments are retained in this snapshot for a faithful downgrade.
REFERENCES = (
    ("audit_logs", "user_id", False, "所属用户 ID，关联 users.id，用于数据归属校验"),
    ("email_challenges", "user_id", True, "绑定邮箱的操作用户 ID；注册或找回密码时为空"),
    ("idempotency_records", "user_id", False, "所属用户 ID，关联 users.id，用于数据归属校验"),
    ("interview_credit_balances", "user_id", False, "权益所属用户 ID，关联 users.id"),
    ("invitation_codes", "user_id", False, "邀请人用户 ID"),
    ("job_profiles", "user_id", False, "所属用户 ID，关联 users.id，用于数据归属校验"),
    ("orders", "user_id", False, "所属用户 ID，关联 users.id，用于数据归属校验"),
    ("outbox_events", "user_id", False, "所属用户 ID，关联 users.id，用于数据归属校验"),
    ("referral_registrations", "invitee_id", False, "验证邮箱并成功注册的受邀用户 ID"),
    ("referral_registrations", "inviter_id", False, "邀请人用户 ID"),
    ("user_consents", "user_id", False, "所属用户 ID，关联 users.id，用于数据归属校验"),
    ("interviews", "user_id", False, "所属用户 ID，关联 users.id，用于数据归属校验"),
    ("promotion_attributions", "user_id", False, "被推广注册的用户 ID"),
    ("feedback", "user_id", False, "所属用户 ID，关联 users.id，用于数据归属校验"),
    ("media_assets", "user_id", False, "所属用户 ID，关联 users.id，用于数据归属校验"),
    ("usage_ledger", "user_id", False, "所属用户 ID，关联 users.id，用于数据归属校验"),
    ("ai_call_logs", "user_id", False, "所属用户 ID，关联 users.id，用于数据归属校验"),
    ("invitation_rewards", "inviter_id", False, "获得奖励的邀请人 ID"),
    ("resume_assets", "user_id", False, "所属用户 ID，关联 users.id，用于数据归属校验"),
    ("user_accounts", "user_id", False, "用户 ID，关联 users.id"),
)
MIXED_REFERENCES = (
    ("audit_logs", "resource_id"),
    ("admin_audit_logs", "resource_id"),
    ("admin_approval_requests", "resource_id"),
    ("outbox_events", "aggregate_id"),
)
OLD_ID_COMMENT = COLUMN_DOCS["users"]["id"].comment


def reference_comment(old_comment):
    return old_comment + "；BIGINT数字编号，关联users.id"


def alias_table(metadata, with_foreign_key=True):
    return sa.Table(
        "user_id_aliases",
        metadata,
        sa.Column(
            "legacy_id",
            sa.String(36),
            primary_key=True,
            comment="迁移前用户标识（UUID）；仅兼容旧令牌、链接及文件路径，不再作为业务主键",
        ),
        sa.Column(
            "user_id",
            sa.BigInteger(),
            *([sa.ForeignKey("users.id", name=ALIAS_FK)] if with_foreign_key else []),
            nullable=False,
            unique=True,
            comment="现行数字用户主键，关联users.id；每个旧标识仅对应一个用户",
        ),
        comment="用户旧标识兼容映射；业务主键及外键已统一为BIGINT数字编号",
        **MYSQL_TABLE_OPTIONS,
    )


def apply_current_schema(metadata):
    metadata.tables["users"].c.id.type = UserId()
    metadata.tables["users"].c.id.autoincrement = False
    metadata.tables["users"].c.id.comment = ID_COMMENT
    metadata.tables["users"].c.uid.comment = UID_COMMENT
    metadata.tables["users"].append_constraint(sa.CheckConstraint("id = uid", name=CHECK_NAME))
    for table, column, _, old in REFERENCES:
        metadata.tables[table].c[column].type = UserId()
        metadata.tables[table].c[column].comment = reference_comment(old)
    aliases = alias_table(metadata)
    aliases.c.user_id.type = UserId()


def mysql_capture_foreign_keys():
    statements = []
    for index, (table, column, _, _) in enumerate(REFERENCES):
        where = (
            f"k.TABLE_SCHEMA=DATABASE() AND k.TABLE_NAME='{table}' AND k.COLUMN_NAME='{column}' "
            "AND k.REFERENCED_TABLE_NAME='users' AND k.REFERENCED_COLUMN_NAME='id'"
        )
        statements.extend(
            [
                f"SET @uid_drop_{index} = COALESCE((SELECT CONCAT('ALTER TABLE `{table}` DROP FOREIGN KEY `', "
                "REPLACE(k.CONSTRAINT_NAME, '`', '``'), '`') FROM information_schema.KEY_COLUMN_USAGE k "
                f"WHERE {where} LIMIT 1), 'DO 0')",
                f"SET @uid_restore_{index} = COALESCE((SELECT CONCAT('ALTER TABLE `{table}` ADD CONSTRAINT `', "
                "REPLACE(k.CONSTRAINT_NAME, '`', '``'), "
                f"'` FOREIGN KEY (`{column}`) REFERENCES `users` (`id`) ON DELETE ', "
                "r.DELETE_RULE, ' ON UPDATE ', r.UPDATE_RULE) FROM information_schema.KEY_COLUMN_USAGE k "
                "JOIN information_schema.REFERENTIAL_CONSTRAINTS r ON r.CONSTRAINT_SCHEMA=k.CONSTRAINT_SCHEMA "
                f"AND r.CONSTRAINT_NAME=k.CONSTRAINT_NAME AND r.TABLE_NAME=k.TABLE_NAME WHERE {where} LIMIT 1), "
                f"'ALTER TABLE `{table}` ADD CONSTRAINT `fk_{table}_{column}_users` FOREIGN KEY (`{column}`) "
                "REFERENCES `users` (`id`)')",
            ]
        )
    return statements


def mysql_change_foreign_keys(action):
    return [
        statement
        for index in range(len(REFERENCES))
        for statement in (
            f"PREPARE uid_fk_change FROM @uid_{action}_{index}",
            "EXECUTE uid_fk_change",
            "DEALLOCATE PREPARE uid_fk_change",
        )
    ]


def remap_statement(dialect, table, column, reverse=False):
    cast = "CHAR" if dialect == "mysql" else "TEXT"
    source = f"CAST(a.user_id AS {cast})" if reverse else "a.legacy_id"
    target = "a.legacy_id" if reverse else f"CAST(a.user_id AS {cast})"
    if dialect == "mysql":
        return f"UPDATE `{table}` t JOIN user_id_aliases a ON t.`{column}`={source} SET t.`{column}`={target}"
    return (
        f"UPDATE `{table}` SET `{column}`=(SELECT {target} FROM user_id_aliases a "
        f"WHERE `{table}`.`{column}`={source}) WHERE EXISTS (SELECT 1 FROM user_id_aliases a "
        f"WHERE `{table}`.`{column}`={source})"
    )


def scoped_key_statements(dialect, reverse=False):
    cast = "CHAR" if dialect == "mysql" else "TEXT"
    source = f"CAST(a.user_id AS {cast})" if reverse else "a.legacy_id"
    target = "a.legacy_id" if reverse else f"CAST(a.user_id AS {cast})"

    def concat(*parts):
        return "CONCAT(" + ", ".join(parts) + ")" if dialect == "mysql" else " || ".join(parts)

    statements = []
    for table, column, prefixes in (
        ("usage_ledger", "idempotency_key", ("welcome:", "invitee:", "inviter:")),
        ("admin_idempotency_records", "scope", ("user:status:", "user:grant:direct:")),
    ):
        for prefix in prefixes:
            old = concat(repr(prefix), source)
            new = concat(repr(prefix), target)
            if prefix == "inviter:":
                condition = f"t.`{column}` LIKE " + concat(old, "':%'")
                new = concat(new, f"SUBSTR(t.`{column}`, LENGTH({old}) + 1)")
            else:
                condition = f"t.`{column}`={old}"
            if dialect == "mysql":
                statements.append(
                    f"UPDATE `{table}` t JOIN user_id_aliases a ON {condition} SET t.`{column}`={new}"
                )
            else:
                condition = condition.replace("t.", f"`{table}`.")
                new = new.replace("t.", f"`{table}`.")
                statements.append(
                    f"UPDATE `{table}` SET `{column}`=(SELECT {new} FROM user_id_aliases a WHERE {condition}) "
                    f"WHERE EXISTS (SELECT 1 FROM user_id_aliases a WHERE {condition})"
                )
    return statements
