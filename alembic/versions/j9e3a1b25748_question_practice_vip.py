"""VIP entitlements and company question practice."""

import sqlalchemy as sa

from alembic import op
from app.db.question_practice_schema_v1 import default_rules, define, practice_media_column, vip_days_column

revision = "j9e3a1b25748"
down_revision = "i8d2f0a14637"
branch_labels = None
depends_on = None


def upgrade():
    metadata = sa.MetaData()
    for name in ("users", "orders", "interviews", "question_items", "interview_companies"):
        sa.Table(
            name,
            metadata,
            sa.Column("id", sa.BigInteger if name == "users" else sa.String(36), primary_key=True),
        )
    tables = define(metadata)
    metadata.create_all(op.get_bind(), tables=tables, checkfirst=False)
    op.bulk_insert(metadata.tables["question_practice_rules"], [default_rules()])
    op.add_column("product_skus", vip_days_column())
    with op.batch_alter_table("media_assets") as batch:
        batch.add_column(practice_media_column(with_fk=False))
        batch.create_foreign_key(
            "fk_media_practice_session", "question_practice_sessions", ["practice_session_id"], ["id"]
        )


def downgrade():
    with op.batch_alter_table("media_assets") as batch:
        batch.drop_constraint("fk_media_practice_session", type_="foreignkey")
        batch.drop_column("practice_session_id")
    op.drop_column("product_skus", "vip_days")
    for name in (
        "question_practice_sessions",
        "question_unlocks",
        "question_unlock_rewards",
        "membership_grants",
        "question_practice_rules",
    ):
        op.drop_table(name)
