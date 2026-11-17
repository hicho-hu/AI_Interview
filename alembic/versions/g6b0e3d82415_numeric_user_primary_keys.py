"""Convert actual user primary and foreign keys to BIGINT using the assigned UIDs."""

import sqlalchemy as sa

from alembic import context, op
from app.db.numeric_user_keys_v1 import (
    ALIAS_FK,
    CHECK_NAME,
    ID_COMMENT,
    MIXED_REFERENCES,
    OLD_ID_COMMENT,
    REFERENCES,
    UID_COMMENT,
    alias_table,
    mysql_capture_foreign_keys,
    mysql_change_foreign_keys,
    reference_comment,
    remap_statement,
    scoped_key_statements,
)
from app.db.user_uid_schema_v1 import UID_COMMENT as OLD_UID_COMMENT

revision = "g6b0e3d82415"
down_revision = "f5a9d2c71304"
branch_labels = None
depends_on = None


def execute(statements):
    for statement in statements:
        op.execute(sa.text(statement))


def alter_keys(reverse=False):
    dialect = op.get_bind().dialect.name
    target = sa.String(36) if reverse else sa.BigInteger()
    previous = sa.BigInteger() if reverse else sa.String(36)
    for table, column, nullable, old in (*REFERENCES, ("users", "id", False, OLD_ID_COMMENT)):
        comment = old if reverse else ID_COMMENT if table == "users" else reference_comment(old)
        if dialect == "sqlite":
            with op.batch_alter_table(table) as batch:
                batch.alter_column(column, type_=target, existing_type=previous, existing_nullable=nullable)
        else:
            op.alter_column(
                table,
                column,
                type_=target,
                existing_type=previous,
                existing_nullable=nullable,
                comment=comment,
            )


def remap(reverse=False):
    dialect = op.get_bind().dialect.name
    execute(remap_statement(dialect, table, column, reverse) for table, column, *_ in REFERENCES)
    execute(remap_statement(dialect, table, column, reverse) for table, column in MIXED_REFERENCES)
    execute(scoped_key_statements(dialect, reverse))
    execute([remap_statement(dialect, "users", "id", reverse)])


def check_references():
    if context.is_offline_mode():
        return
    bind = op.get_bind()
    for table, column, *_ in (*REFERENCES, ("user_id_aliases", "user_id")):
        orphan = bind.scalar(
            sa.text(
                f"SELECT COUNT(*) FROM `{table}` t LEFT JOIN users u ON t.`{column}`=u.id "
                f"WHERE t.`{column}` IS NOT NULL AND u.id IS NULL"
            )
        )
        if orphan:
            raise RuntimeError("数字用户ID迁移存在未关联记录：" + table)


def upgrade():
    dialect = op.get_bind().dialect.name
    table = alias_table(sa.MetaData(), with_foreign_key=False)
    op.create_table(
        table.name, *[column._copy() for column in table.c], comment=table.comment, **dict(table.kwargs)
    )
    cast = "CHAR" if dialect == "mysql" else "TEXT"
    execute(
        [
            f"INSERT INTO user_id_aliases (legacy_id, user_id) SELECT id, uid FROM users WHERE id<>CAST(uid AS {cast})"
        ]
    )
    if dialect == "mysql":
        execute(mysql_capture_foreign_keys())
        execute(mysql_change_foreign_keys("drop"))
    remap()
    alter_keys()
    if dialect == "sqlite":
        with op.batch_alter_table("users") as batch:
            batch.create_check_constraint(CHECK_NAME, "id = uid")
        with op.batch_alter_table("user_id_aliases") as batch:
            batch.create_foreign_key(ALIAS_FK, "users", ["user_id"], ["id"])
    else:
        op.alter_column(
            "users", "uid", existing_type=sa.BigInteger(), existing_nullable=False, comment=UID_COMMENT
        )
        op.create_check_constraint(CHECK_NAME, "users", "id = uid")
        execute(mysql_change_foreign_keys("restore"))
        op.create_foreign_key(ALIAS_FK, "user_id_aliases", "users", ["user_id"], ["id"])
    check_references()


def downgrade():
    dialect = op.get_bind().dialect.name
    if dialect == "sqlite":
        with op.batch_alter_table("user_id_aliases") as batch:
            batch.drop_constraint(ALIAS_FK, type_="foreignkey")
        with op.batch_alter_table("users") as batch:
            batch.drop_constraint(CHECK_NAME, type_="check")
    else:
        op.drop_constraint(ALIAS_FK, "user_id_aliases", type_="foreignkey")
        execute(mysql_capture_foreign_keys())
        execute(mysql_change_foreign_keys("drop"))
        op.drop_constraint(CHECK_NAME, "users", type_="check")
    alter_keys(reverse=True)
    remap(reverse=True)
    if dialect == "mysql":
        op.alter_column(
            "users", "uid", existing_type=sa.BigInteger(), existing_nullable=False, comment=OLD_UID_COMMENT
        )
        execute(mysql_change_foreign_keys("restore"))
    op.drop_table("user_id_aliases")
