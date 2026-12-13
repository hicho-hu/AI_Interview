"""Anonymous/owned feedback, durable submission keys and three processing states."""

import sqlalchemy as sa

from alembic import op
from app.db.feedback_schema_v1 import CATEGORY_COMMENT, KEY_INDEX, STATUS_COMMENT, USER_COMMENT, columns
from app.db.numeric_user_keys_v1 import reference_comment
from app.db.schema_docs_v1 import COLUMN_DOCS

revision = "p5e9a718bd04"
down_revision = "o4d8f607ac93"
branch_labels = None
depends_on = None


def comments(values):
    if op.get_context().dialect.name == "mysql":
        for name, value in values.items():
            op.alter_column("feedback", name, existing_type=sa.String(30), existing_nullable=False, comment=value)


def owner_nullable(nullable, comment):
    with op.batch_alter_table("feedback") as batch:
        batch.alter_column("user_id", existing_type=sa.BigInteger(), nullable=nullable,
                           existing_nullable=not nullable, comment=comment)


def upgrade():
    owner_nullable(True, USER_COMMENT)
    for column in columns():
        op.add_column("feedback", column)
    op.create_index(KEY_INDEX, "feedback", ["submission_key_hash"], unique=True)
    comments({"category": CATEGORY_COMMENT, "status": STATUS_COMMENT})


def downgrade():
    # Never delete or assign invented users to anonymous feedback in order to downgrade.
    if not op.get_context().as_sql and op.get_bind().scalar(sa.text("SELECT COUNT(*) FROM feedback WHERE user_id IS NULL")):
        raise RuntimeError("存在匿名反馈，不能恢复用户ID非空约束；请先导出并处理匿名记录后再降级")
    if op.get_context().dialect.name == "sqlite":
        op.drop_index(KEY_INDEX, table_name="feedback")
    for column in reversed(columns()):
        op.drop_column("feedback", column.name)
    comments({name: COLUMN_DOCS["feedback"][name].comment for name in ("category", "status")})
    owner_nullable(False, reference_comment(COLUMN_DOCS["feedback"]["user_id"].comment))
