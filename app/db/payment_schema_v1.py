"""Immutable payment attempt schema; payment secrets remain outside the database."""

import sqlalchemy as sa

from app.core.security import new_id, utcnow
from app.db.types import MYSQL_TABLE_OPTIONS, LongText, UTCDateTime

CHANNEL_COMMENT = "支付渠道配置元数据；微信Native及JSAPI配置加密保存，真实密钥仅保存在服务器环境或Secret文件"


def apply_channel_comments(metadata):
    metadata.tables["payment_channel_configs"].comment = CHANNEL_COMMENT


def define(metadata, include_references=False):
    if include_references and "orders" not in metadata.tables:
        sa.Table("orders", metadata, sa.Column("id", sa.String(36), primary_key=True))

    def col(name, kind, comment, *args, **kwargs):
        return sa.Column(name, kind, *args, comment=comment, nullable=kwargs.pop("nullable", False), **kwargs)

    return sa.Table(
        "payment_transactions",
        metadata,
        col("id", sa.String(36), "支付记录ID，UUID", primary_key=True, default=new_id),
        col("created_at", UTCDateTime(), "创建时间（UTC）", default=utcnow),
        col("updated_at", UTCDateTime(), "更新时间（UTC）", default=utcnow, onupdate=utcnow),
        col(
            "order_id",
            sa.String(36),
            "本系统订单ID，唯一关联orders.id；一笔订单固定一种支付方式",
            sa.ForeignKey("orders.id"),
            unique=True,
        ),
        col(
            "out_trade_no",
            sa.String(32),
            "微信商户订单号，由订单UUID去连字符确定性生成，唯一且重试不变",
            unique=True,
        ),
        col("method", sa.String(16), "微信支付方式：NATIVE=网页扫码，JSAPI=小程序原生支付"),
        col("merchant_id", sa.String(32), "下单商户号快照，核对回调及主动查单，不随渠道配置变更"),
        col("app_id", sa.String(80), "下单AppID快照；必须与商户号绑定，JSAPI须与付款人openid所属AppID一致"),
        col("notify_url", sa.String(500), "下单时公开HTTPS回调地址快照；重试保持不变"),
        col("description", sa.String(127), "下单商品名称快照，展示于微信账单，最多127字符"),
        col("amount_minor", sa.Integer, "应付金额快照，单位人民币分，必须等于orders.amount_minor"),
        col("currency", sa.String(3), "支付币种快照，固定CNY"),
        col("status", sa.String(16), "状态：PENDING=待确认，SUCCEEDED=已支付到账，CLOSED=微信已确认关闭"),
        col("request_encrypted", LongText, "固定下单请求密文；JSAPI付款人openid仅加密保存，不向其他用户提供"),
        col(
            "result_encrypted",
            LongText,
            "预支付结果密文，仅保存二维码链接或prepay_id，不保存密钥或原始回调",
            nullable=True,
        ),
        col("expires_at", UTCDateTime(), "本次支付到期时间（UTC），创建后30分钟；到期不自行认定支付失败"),
        col(
            "transaction_id",
            sa.String(64),
            "微信支付交易号；回调或主动查单验签并核对后保存，唯一",
            nullable=True,
            unique=True,
        ),
        comment="微信支付API v3交易及幂等上下文；商户私钥和API v3密钥不入库",
        **MYSQL_TABLE_OPTIONS,
    )
