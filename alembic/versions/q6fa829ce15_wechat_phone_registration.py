"""Gate new WeChat identities on verified phone registration and link web accounts."""

import sqlalchemy as sa

from alembic import op
from app.db.wechat_schema_v1 import TABLES, define, sms_context_column

revision = "q6fa829ce15"
down_revision = "p5e9a718bd04"
branch_labels = None
depends_on = None


def upgrade():
    metadata = sa.MetaData()
    for table in define(metadata, include_references=True):
        op.execute(sa.schema.CreateTable(table))
        for index in sorted(table.indexes, key=lambda item: item.name):
            op.execute(sa.schema.CreateIndex(index))
    op.add_column("sms_challenges", sms_context_column())


def downgrade():
    if not op.get_context().as_sql:
        bound = op.get_bind().scalar(sa.text("SELECT COUNT(*) FROM wechat_identities WHERE user_id IS NOT NULL"))
        proofs = op.get_bind().scalar(sa.text("SELECT COUNT(*) FROM sms_challenges WHERE context_hash IS NOT NULL"))
        if bound or proofs:
            raise RuntimeError("已有微信账号关联或专属验证码，不能直接降级删除身份关系；请先备份并处理关联记录")
    op.drop_column("sms_challenges", "context_hash")
    for name in reversed(TABLES):
        op.drop_table(name)
