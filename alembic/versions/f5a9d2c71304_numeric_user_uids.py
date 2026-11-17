"""Add stable sequential public user UIDs without rewriting business ownership."""

import sqlalchemy as sa

from alembic import context, op
from app.db.user_uid_schema_v1 import (
    UID_COMMENT,
    UID_INDEX,
    backfill_statement,
    seed_statement,
    sequence_table,
    uid_column,
)

revision = "f5a9d2c71304"
down_revision = "e913c5ab7d20"
branch_labels = None
depends_on = None


def upgrade():
    bind = op.get_bind()
    offline = context.is_offline_mode()
    if offline or not sa.inspect(bind).has_table("user_uid_sequences"):
        table = sequence_table(sa.MetaData())
        op.create_table(
            table.name,
            *[column._copy() for column in table.columns],
            comment=table.comment,
            **dict(table.kwargs),
        )
    if offline or "uid" not in {c["name"] for c in sa.inspect(bind).get_columns("users")}:
        op.add_column("users", uid_column(nullable=True))
    op.execute(sa.text(backfill_statement(bind.dialect.name)))
    op.execute(sa.text(seed_statement()))
    if bind.dialect.name == "sqlite":
        with op.batch_alter_table("users") as batch:
            batch.alter_column("uid", existing_type=sa.BigInteger(), nullable=False)
    else:
        op.alter_column(
            "users",
            "uid",
            existing_type=sa.BigInteger(),
            nullable=False,
            existing_comment=UID_COMMENT,
        )
    if offline or UID_INDEX not in {index["name"] for index in sa.inspect(bind).get_indexes("users")}:
        op.create_index(UID_INDEX, "users", ["uid"], unique=True)


def downgrade():
    if op.get_bind().dialect.name == "sqlite":
        op.drop_index(UID_INDEX, table_name="users")
        with op.batch_alter_table("users") as batch:
            batch.drop_column("uid")
    else:
        op.drop_column("users", "uid")
    op.drop_table("user_uid_sequences")
