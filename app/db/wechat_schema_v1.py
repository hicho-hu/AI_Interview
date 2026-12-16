"""Immutable WeChat identity linking and registration-gate schema snapshot."""

import sqlalchemy as sa

from app.core.security import new_id, utcnow
from app.db.types import MYSQL_TABLE_OPTIONS, LongText, UserId, UTCDateTime

TABLES = ("wechat_identities", "wechat_login_requests")


def sms_context_column():
    return sa.Column("context_hash", sa.String(64), nullable=True,
                     comment="验证码验证场景HMAC；微信注册关联待注册凭证，普通Web验证码为空，禁止跨场景消费")


def define(metadata, include_references=False):
    if include_references and "users" not in metadata.tables:
        sa.Table("users", metadata, sa.Column("id", UserId(), primary_key=True))

    def column(name, kind, comment, *constraints, **kwargs):
        return sa.Column(name, kind, *constraints, nullable=kwargs.pop("nullable", False), comment=comment, **kwargs)

    def table(name, comment, *fields):
        return sa.Table(name, metadata,
                        column("id", sa.String(36), "记录ID，UUID", primary_key=True, default=new_id),
                        column("created_at", UTCDateTime(), "创建时间（UTC）", default=utcnow),
                        column("updated_at", UTCDateTime(), "更新时间（UTC）", default=utcnow, onupdate=utcnow),
                        *fields, comment=comment, **MYSQL_TABLE_OPTIONS)

    identities = table("wechat_identities", "微信小程序身份与用户账号关联；新身份验证手机号前不创建用户、不发放权益",
        column("subject_hash", sa.String(64), "小程序AppID与微信openid的HMAC，唯一标识微信身份；不保存原始openid", unique=True),
        column("app_id", sa.String(80), "微信小程序公开AppID，用于身份命名空间，不是AppSecret"),
        column("user_id", UserId(), "已关联用户，BIGINT关联users.id；手机号注册完成前或注销清理后为空",
               sa.ForeignKey("users.id"), nullable=True, index=True))
    requests = table("wechat_login_requests", "微信登录请求、短期待注册凭证及加密幂等回执；不保存微信code或session_key明文",
        column("request_key_hash", sa.String(64), "微信登录幂等键HMAC，唯一；旧客户端未传键时使用code的HMAC派生", unique=True),
        column("request_hash", sa.String(64), "登录code及展示昵称的请求HMAC，同键换参拒绝"),
        column("identity_id", sa.String(36), "微信身份关联，关联wechat_identities.id；兑换code前为空",
               sa.ForeignKey("wechat_identities.id"), nullable=True, index=True),
        column("ticket_hash", sa.String(64), "待手机号注册凭证HMAC，唯一；原始凭证仅通过加密回执恢复", nullable=True, unique=True),
        column("ip_hash", sa.String(64), "请求来源IP的HMAC，用于持久化限流；不保存明文IP，注销清理后为空", nullable=True),
        column("status", sa.String(24), "状态：EXCHANGING=兑换中，PHONE_REQUIRED=待验证手机号，AUTHENTICATED=已有用户登录，COMPLETED=手机号注册完成，FAILED=失败"),
        column("error_code", sa.String(64), "失败业务错误码，不保存微信密钥、原始响应或用户资料", nullable=True),
        column("result_encrypted", LongText, "登录或待注册结果密文；可能含短期凭证或用户令牌，注销后清除", nullable=True),
        column("expires_at", UTCDateTime(), "请求幂等回执与待注册凭证的失效时间（UTC），默认10分钟"),
        column("completed_at", UTCDateTime(), "完成已有用户登录或手机号注册的时间（UTC）", nullable=True))
    sa.Index("ix_wechat_login_ip_time", requests.c.ip_hash, requests.c.created_at)
    return identities, requests
