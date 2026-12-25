"""Add content-free realtime interview quality telemetry."""

import sqlalchemy as sa

from alembic import op
from app.db.realtime_schema_v1 import TURN_TYPE_COMMENT, define

revision = "t9de852ac43"
down_revision = "s8cd741fb32"
branch_labels = None
depends_on = None


def upgrade():
    table = define(sa.MetaData(), references=True)
    op.execute(sa.schema.CreateTable(table))
    for index in sorted(table.indexes, key=lambda item: item.name):
        op.execute(sa.schema.CreateIndex(index))
    if op.get_context().dialect.name == "mysql":
        op.alter_column("interview_turns", "turn_type", existing_type=sa.String(24), existing_nullable=False,
                        comment=TURN_TYPE_COMMENT)


def downgrade():
    op.drop_table("interview_realtime_metrics")
    if op.get_context().dialect.name == "mysql":
        op.alter_column("interview_turns", "turn_type", existing_type=sa.String(24), existing_nullable=False,
                        comment="题目类型：QUESTION=主问题，FOLLOW_UP=追问，CLARIFICATION=澄清")
