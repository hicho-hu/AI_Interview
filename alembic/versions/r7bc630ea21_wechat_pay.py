"""Persist WeChat Pay API v3 payment attempts and immutable merchant context."""

import sqlalchemy as sa

from alembic import op
from app.db.payment_schema_v1 import CHANNEL_COMMENT, define

revision = "r7bc630ea21"
down_revision = "q6fa829ce15"
branch_labels = None
depends_on = None


def upgrade():
    table = define(sa.MetaData(), include_references=True)
    op.execute(sa.schema.CreateTable(table))
    if op.get_bind().dialect.name == "mysql":
        op.create_table_comment("payment_channel_configs", CHANNEL_COMMENT)


def downgrade():
    if not op.get_context().as_sql and op.get_bind().scalar(
        sa.text("SELECT COUNT(*) FROM payment_transactions")
    ):
        raise RuntimeError("已有真实支付上下文，不能直接删除；请备份并核实所有交易后处理")
    op.drop_table("payment_transactions")
    if op.get_bind().dialect.name == "mysql":
        op.create_table_comment(
            "payment_channel_configs", "支付配置元数据；只保存密钥托管引用，真实适配器另行接入"
        )
