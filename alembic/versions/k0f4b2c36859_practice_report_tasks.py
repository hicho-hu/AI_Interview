"""Generate practice reviews through the durable outbox."""

import sqlalchemy as sa

from alembic import op
from app.db.experience_feedback_schema_v1 import define as define_feedback
from app.db.question_practice_schema_v1 import define
from app.db.question_practice_schema_v2 import STATUS_COMMENT, report_task_column

revision = "k0f4b2c36859"
down_revision = "j9e3a1b25748"
branch_labels = None
depends_on = None


def upgrade():
    metadata = sa.MetaData()
    for name in ("users", "interviews", "question_practice_sessions"):
        sa.Table(name, metadata, sa.Column("id", sa.BigInteger if name == "users" else sa.String(36), primary_key=True))
    feedback = define_feedback(metadata)
    metadata.create_all(op.get_bind(), tables=[feedback], checkfirst=False)
    with op.batch_alter_table("question_practice_sessions") as batch:
        batch.add_column(report_task_column(with_fk=False))
        batch.create_foreign_key("fk_practice_report_task", "outbox_events", ["report_task_id"], ["id"])
    if op.get_bind().dialect.name == "mysql":
        op.alter_column("question_practice_sessions", "status", existing_type=sa.String(24), existing_nullable=False, comment=STATUS_COMMENT)


def downgrade():
    op.drop_table("experience_feedback")
    with op.batch_alter_table("question_practice_sessions") as batch:
        batch.drop_constraint("fk_practice_report_task", type_="foreignkey")
        batch.drop_column("report_task_id")
    if op.get_bind().dialect.name == "mysql":
        metadata = sa.MetaData()
        for name in ("users", "orders", "interviews", "question_items", "interview_companies"):
            sa.Table(name, metadata, sa.Column("id", sa.String(36), primary_key=True))
        define(metadata)
        op.alter_column("question_practice_sessions", "status", existing_type=sa.String(24), existing_nullable=False,
                        comment=metadata.tables["question_practice_sessions"].c.status.comment)
