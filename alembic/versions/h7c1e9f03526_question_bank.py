"""Create licensed question sources, normalized bank and crawl run history."""

import sqlalchemy as sa

from alembic import op
from app.db.question_bank_schema_v1 import define

revision = "h7c1e9f03526"
down_revision = "g6b0e3d82415"
branch_labels = None
depends_on = None


def upgrade():
    metadata = sa.MetaData()
    define(metadata)
    metadata.create_all(op.get_bind(), tables=list(metadata.tables.values()))


def downgrade():
    for name in ("question_crawl_runs", "question_items", "question_sources"):
        op.drop_table(name)
