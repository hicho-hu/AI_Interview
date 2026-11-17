"""Company directory, many-to-many question links and licensed source index."""

import json

import sqlalchemy as sa

from alembic import context, op
from app.db.question_catalog_data_v1 import company_rows, position_rows
from app.db.question_company_schema_v1 import SOURCE_TYPE_COMMENT, define
from app.db.question_position_schema_v1 import define as define_positions

revision = "i8d2f0a14637"
down_revision = "h7c1e9f03526"
branch_labels = None
depends_on = None


def upgrade():
    metadata = sa.MetaData()
    for name in ("question_items", "question_sources"):
        sa.Table(name, metadata, sa.Column("id", sa.String(36), primary_key=True))
    tables = (*define(metadata), *define_positions(metadata))
    metadata.create_all(op.get_bind(), tables=tables, checkfirst=False)
    rows = company_rows()
    if context.is_offline_mode():
        rows = [
            {**row, "aliases_json": op.inline_literal(json.dumps(row["aliases_json"], ensure_ascii=False))}
            for row in rows
        ]
    op.bulk_insert(metadata.tables["interview_companies"], rows, multiinsert=False)
    op.bulk_insert(metadata.tables["interview_positions"], position_rows())
    if op.get_bind().dialect.name == "mysql":
        op.alter_column(
            "question_sources",
            "source_type",
            existing_type=sa.String(16),
            existing_nullable=False,
            comment=SOURCE_TYPE_COMMENT,
        )


def downgrade():
    for name in (
        "question_position_links",
        "interview_positions",
        "question_source_entries",
        "question_company_links",
        "interview_companies",
    ):
        op.drop_table(name)
    if op.get_bind().dialect.name == "mysql":
        op.alter_column(
            "question_sources",
            "source_type",
            existing_type=sa.String(16),
            existing_nullable=False,
            comment="来源类型：GITHUB/RSS",
        )
