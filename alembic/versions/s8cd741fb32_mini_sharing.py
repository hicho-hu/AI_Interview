"""Add privacy-controlled mini-program sharing, challenge sessions and attribution."""

import sqlalchemy as sa

from alembic import op
from app.db.share_schema_v1 import define

revision = "s8cd741fb32"
down_revision = "r7bc630ea21"
branch_labels = None
depends_on = None


def upgrade():
    for table in define(sa.MetaData(), references=True):
        op.execute(sa.schema.CreateTable(table))
        for index in sorted(table.indexes, key=lambda item: item.name):
            op.execute(sa.schema.CreateIndex(index))


def downgrade():
    if not op.get_context().as_sql and op.get_bind().scalar(sa.text("SELECT COUNT(*) FROM share_links")):
        raise RuntimeError("已有分享与归因记录，请先备份并核实后再回退")
    for name in ("share_replies", "share_challenges", "share_conversions", "share_visits", "share_links"):
        op.drop_table(name)
