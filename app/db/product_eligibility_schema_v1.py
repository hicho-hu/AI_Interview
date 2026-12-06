"""Frozen product purchase-eligibility fields for revision n3c7e5f69b82."""

import sqlalchemy as sa


def columns():
    return (
        sa.Column(
            "new_user_only",
            sa.Boolean(),
            nullable=False,
            default=False,
            server_default=sa.false(),
            comment="是否仅限新用户首单：须在注册时限内且从未成功支付；退款不恢复资格",
        ),
        sa.Column(
            "new_user_window_days",
            sa.Integer(),
            nullable=False,
            default=7,
            server_default="7",
            comment="新用户首单可购注册时限，单位24小时天数，1至365天；仅new_user_only为真时生效",
        ),
    )
