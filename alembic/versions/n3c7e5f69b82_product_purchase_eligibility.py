"""Enforce configurable newcomer-only purchase eligibility on product versions."""

import sqlalchemy as sa

from alembic import op
from app.db.product_eligibility_schema_v1 import columns

revision = "n3c7e5f69b82"
down_revision = "m2b6d4e58a71"
branch_labels = None
depends_on = None


def upgrade():
    for column in columns():
        op.add_column("product_skus", column)
    # Backfill known historical newcomer offers; prices and purchased entitlements stay intact.
    op.execute(
        sa.text(
            "UPDATE product_skus SET new_user_only=TRUE WHERE code='T_3' OR (code='STARTER' AND (name LIKE '%启航%' OR name LIKE '%新手%'))"
        )
    )


def downgrade():
    op.drop_column("product_skus", "new_user_window_days")
    op.drop_column("product_skus", "new_user_only")
