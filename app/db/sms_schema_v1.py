"""Immutable SMS and verified-phone schema for o4d8f607ac93."""

import sqlalchemy as sa

from app.core.security import new_id, utcnow
from app.db.types import MYSQL_TABLE_OPTIONS, LongText, UserId, UTCDateTime

TABLES = ("sms_channels", "sms_template_configs", "sms_challenges")


def phone_columns():
    return (
        sa.Column("login_phone_hash", sa.String(64), nullable=True, comment="已验证登录手机号的HMAC；唯一索引uq_account_login_phone，历史未验证联系号码不自动绑定"),
        sa.Column("login_phone_encrypted", LongText, nullable=True, comment="已验证登录手机号密文；独立于可选联系手机号，用于登录和短信安全操作"),
        sa.Column("phone_verified_at", UTCDateTime(), nullable=True, comment="当前登录手机号验证成功时间（UTC）；换绑更新，注销清空"),
    )


def channel_seed():
    return {"id": "default", "enabled": False, "assets": {"signatures": [], "templates": []},
            "created_at": sa.func.current_timestamp(), "updated_at": sa.func.current_timestamp()}


def define(metadata, include_references=False):
    if include_references:
        for name, id_type in (("users", UserId()), ("admin_users", sa.String(36))):
            if name not in metadata.tables:
                sa.Table(name, metadata, sa.Column("id", id_type, primary_key=True))

    def c(name, kind, comment, **kwargs):
        return sa.Column(name, kind, nullable=kwargs.pop("nullable", False), comment=comment, **kwargs)

    def table(name, comment, *fields):
        return sa.Table(name, metadata,
            c("id", sa.String(36), "记录ID：通道固定default，其余为UUID", primary_key=True, default=new_id),
            c("created_at", UTCDateTime(), "创建时间（UTC）", default=utcnow),
            c("updated_at", UTCDateTime(), "更新时间（UTC）", default=utcnow, onupdate=utcnow),
            *fields, comment=comment, **MYSQL_TABLE_OPTIONS)

    channel = table("sms_channels", "短信通道开关及阿里云签名/模板只读快照；不存AccessKey或Secret",
        c("enabled", sa.Boolean(), "是否开放短信账号业务；false时拒绝新发送，已发验证码仍按原有效期验证", default=False),
        c("assets", sa.JSON(), "阿里云签名和模板列表快照；含审核状态、模板正文和绑定签名，不含用户手机号或验证码"),
        c("synced_at", UTCDateTime(), "最近一次成功从阿里云同步时间（UTC）", nullable=True),
        sa.Column("updated_by", sa.String(36), sa.ForeignKey("admin_users.id"), nullable=True, comment="最近同步或调整通道的管理员，关联admin_users.id；初始化为空"))
    configs = table("sms_template_configs", "短信业务用途与阿里云模板的版本化映射；取各用途最新版本，旧版本供已发送挑战追溯",
        c("purpose", sa.String(24), "用途：REGISTER=注册，LOGIN=登录，BIND_PHONE=首次绑定，CHANGE_PHONE=换绑，RESET_PASSWORD=重置密码"),
        c("version", sa.Integer(), "同用途从1递增的配置版本；与purpose联合唯一"),
        c("enabled", sa.Boolean(), "该用途是否允许发送验证码"),
        c("sign_name", sa.String(50), "阿里云审核通过的签名名称"),
        c("template_code", sa.String(64), "阿里云验证码模板Code，SMS_开头"),
        c("code_variable", sa.String(32), "模板中的验证码变量名，不含${}，通常为code"),
        c("template_params", sa.JSON(), "除验证码外的固定模板变量键值；验证码不得在此配置"),
        c("ttl_seconds", sa.Integer(), "验证码有效时长，单位秒，60至300；实际不超过短信模板声明的5分钟"),
        c("reason", sa.String(500), "管理员配置变更原因"),
        sa.Column("created_by", sa.String(36), sa.ForeignKey("admin_users.id"), nullable=False, comment="发布配置的管理员ID，关联admin_users.id"),
        sa.UniqueConstraint("purpose", "version", name="uq_sms_purpose_version"),
        sa.CheckConstraint("ttl_seconds BETWEEN 60 AND 300", name="ck_sms_ttl_seconds"))
    challenges = table("sms_challenges", "持久化验证码挑战、发送幂等和尝试次数；明文验证码不落库，供应商超时不自动重发",
        c("request_key_hash", sa.String(64), "发送请求幂等键的HMAC，全局唯一", unique=True),
        c("request_hash", sa.String(64), "发送目标、用途、角色和操作用户的HMAC，防止幂等键被换参复用"),
        c("phone_hash", sa.String(64), "规范化中国大陆手机号的HMAC，用于身份限定和持久化发信限额"),
        c("phone_encrypted", LongText, "接收手机号密文；管理台仅展示掩码，注销时清除", nullable=True),
        c("ip_hash", sa.String(64), "发送来源IP的HMAC，用于跨进程持久化限流，不保存明文IP"),
        c("purpose", sa.String(24), "限定用途：REGISTER/LOGIN/BIND_PHONE/CHANGE_PHONE/RESET_PASSWORD"),
        c("phone_role", sa.String(12), "号码角色：TARGET=目标号码；CURRENT=换绑时验证当前已绑定号码"),
        sa.Column("user_id", UserId(), sa.ForeignKey("users.id"), nullable=True, comment="绑定/换绑操作用户，关联users.id；公开登录注册发送时为空"),
        c("auth_version", sa.Integer(), "绑定/换绑发信时的用户会话版本快照，其他用途为0"),
        sa.Column("config_id", sa.String(36), sa.ForeignKey("sms_template_configs.id"), nullable=False, comment="发送采用的模板配置版本ID，关联sms_template_configs.id"),
        c("code_hash", sa.String(64), "验证码和挑战ID绑定的HMAC，不保存明文验证码"),
        c("status", sa.String(16), "状态：SENDING=发送中，SENT=已提交，UNKNOWN=提交结果未知，FAILED=拒绝，USED=已消费，LOCKED=失败锁定，SUPERSEDED=被新码替代，ERASED=已注销"),
        c("attempts", sa.Integer(), "错误验证码累计次数，最多5次；错误请求事务结束后仍持久化", default=0),
        c("expires_at", UTCDateTime(), "验证码到期时间（UTC），创建时冻结，配置变更不延长"),
        c("used_at", UTCDateTime(), "成功消费时间（UTC）；未消费为空", nullable=True),
        c("biz_id", sa.String(100), "阿里云发送回执ID；用于查询提交结果，不代表终端送达", nullable=True),
        c("error_code", sa.String(80), "脱敏后的本系统发送错误码；无供应商原始错误或签名请求", nullable=True),
        c("consume_key_hash", sa.String(64), "成功账号操作幂等键HMAC；仅同键同参允许重取已提交结果", nullable=True),
        c("consume_request_hash", sa.String(64), "成功账号操作完整参数的HMAC，不保存密码或明文验证码", nullable=True),
        c("result_encrypted", LongText, "账号操作成功结果密文，用于幂等恢复；含令牌，不对管台展示，注销时清除", nullable=True),
        sa.Index("ix_sms_phone_created", "phone_hash", "created_at"),
        sa.Index("ix_sms_ip_created", "ip_hash", "created_at"),
        sa.Index("ix_sms_owner_created", "user_id", "created_at"),
        sa.CheckConstraint("attempts BETWEEN 0 AND 5", name="ck_sms_attempts"))
    return channel, configs, challenges
