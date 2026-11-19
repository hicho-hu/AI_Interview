"""Persist five-minute Chinese big-tech question collection targets."""

import sqlalchemy as sa

from alembic import op
from app.db.question_collection_schema_v1 import define

revision = "l1a5c3d47960"
down_revision = "k0f4b2c36859"
branch_labels = None
depends_on = None


def upgrade():
    metadata = sa.MetaData()
    table = define(metadata)
    metadata.create_all(op.get_bind(), tables=[table], checkfirst=False)


def downgrade():
    op.drop_table("question_collection_jobs")
