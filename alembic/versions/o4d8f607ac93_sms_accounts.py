"""Versioned SMS templates, durable verification challenges and verified phone identity."""

import json

import sqlalchemy as sa

from alembic import op
from app.db.sms_schema_v1 import TABLES, channel_seed, define, phone_columns

revision = "o4d8f607ac93"
down_revision = "n3c7e5f69b82"
branch_labels = None
depends_on = None


def upgrade():
    for column in phone_columns():
        op.add_column("user_accounts", column)
    op.create_index("uq_account_login_phone", "user_accounts", ["login_phone_hash"], unique=True)
    metadata = sa.MetaData()
    tables = define(metadata, include_references=True)
    for table in tables:
        op.execute(sa.schema.CreateTable(table))
        for index in sorted(table.indexes, key=lambda item: item.name):
            op.execute(sa.schema.CreateIndex(index))
    values = channel_seed()
    values["assets"] = sa.literal(json.dumps(values["assets"]), sa.String())
    op.execute(tables[0].insert().values(**values))


def downgrade():
    for name in reversed(TABLES):
        op.drop_table(name)
    # MySQL removes this single-column index with the column; SQLite needs an explicit drop.
    if op.get_context().dialect.name == "sqlite":
        op.drop_index("uq_account_login_phone", table_name="user_accounts")
    for column in reversed(phone_columns()):
        op.drop_column("user_accounts", column.name)
