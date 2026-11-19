"""Local question delivery and cloud idempotent ingestion."""

import sqlalchemy as sa

from alembic import op
from app.db.question_sync_schema_v1 import define

revision = "m2b6d4e58a71"
down_revision = "l1a5c3d47960"
branch_labels = None
depends_on = None


def upgrade():
    metadata = sa.MetaData()
    metadata.create_all(op.get_bind(), tables=list(define(metadata)), checkfirst=False)


def downgrade():
    for name in (
        "question_sync_entities",
        "question_sync_receipts",
        "question_sync_batches",
        "question_sync_states",
        "question_sync_targets",
    ):
        op.drop_table(name)
