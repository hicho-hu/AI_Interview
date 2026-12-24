"""Frozen mini-program sharing and privacy-controlled public snapshots."""

import sqlalchemy as sa

from app.core.security import new_id, utcnow
from app.db.types import MYSQL_TABLE_OPTIONS, LongText, UserId, UTCDateTime


def define(metadata, references=False):
    if references:
        sa.Table("users", metadata, sa.Column("id", UserId(), primary_key=True))

    def col(name, kind, comment, *args, **kwargs):
        return sa.Column(name, kind, *args, comment=comment, nullable=kwargs.pop("nullable", False), **kwargs)

    def identity():
        return [
            col("id", sa.String(36), "业务记录ID（UUID）", primary_key=True, default=new_id),
            col("created_at", UTCDateTime(), "创建时间（UTC）", default=utcnow),
            col("updated_at", UTCDateTime(), "更新时间（UTC）", default=utcnow, onupdate=utcnow),
        ]

    def owner():
        return col("user_id", UserId(), "所属用户数字ID，关联users.id", sa.ForeignKey("users.id"), index=True)

    links = sa.Table(
        "share_links",
        metadata,
        *identity(),
        owner(),
        col("token", sa.String(32), "公开分享凭证，仅用于访问白名单快照；小程序码scene参数", unique=True),
        col(
            "scene",
            sa.String(20),
            "场景：INVITE邀请、REPORT报告、CHALLENGE同题挑战、BANK题库、ACHIEVEMENT成长、HELP求助",
            index=True,
        ),
        col("source_id", sa.String(36), "私有来源面试或题库ID，仅供owner管理，不返回公开端", nullable=True),
        col(
            "snapshot_encrypted", LongText, "用户确认的公开快照密文，不包含简历、公司、原始回答或私有资源地址"
        ),
        col(
            "question_hash",
            sa.String(64),
            "通用题目内容摘要，用于跨分享去重及计算非VIP解锁次数",
            nullable=True,
        ),
        col("status", sa.String(16), "状态：ACTIVE可访问、REVOKED已撤回", default="ACTIVE"),
        col("expires_at", UTCDateTime(), "公开链接有效期（UTC），默认30天"),
        comment="小程序六类分享的可撤回、可过期的最小化公开快照",
        **MYSQL_TABLE_OPTIONS,
    )
    visits = sa.Table(
        "share_visits",
        metadata,
        *identity(),
        col(
            "share_id",
            sa.String(36),
            "访问的分享ID，关联share_links.id",
            sa.ForeignKey("share_links.id"),
            index=True,
        ),
        col("visitor_hash", sa.String(64), "客户端随机访客标识的服务端摘要，不采集手机号或设备指纹"),
        col(
            "user_id",
            UserId(),
            "登录后的访问者ID，关联users.id；匿名时为空",
            sa.ForeignKey("users.id"),
            nullable=True,
            index=True,
        ),
        sa.UniqueConstraint("share_id", "visitor_hash", name="uq_share_visitor"),
        comment="分享独立访问记录；同一分享与匿名标识重复访问不重复计数",
        **MYSQL_TABLE_OPTIONS,
    )
    conversions = sa.Table(
        "share_conversions",
        metadata,
        *identity(),
        col(
            "share_id",
            sa.String(36),
            "归因分享ID，关联share_links.id",
            sa.ForeignKey("share_links.id"),
            index=True,
        ),
        owner(),
        col(
            "event",
            sa.String(24),
            "转化：REGISTER新增注册、FIRST_INTERVIEW首次模拟面试、FIRST_PAYMENT首次成功支付",
        ),
        col("resource_id", sa.String(36), "转化对应用户、面试或订单ID，仅管台统计使用"),
        sa.UniqueConstraint("user_id", "event", name="uq_share_conversion"),
        comment="服务端核验的七日首次触点转化，同一用户每种转化仅计一次",
        **MYSQL_TABLE_OPTIONS,
    )
    challenges = sa.Table(
        "share_challenges",
        metadata,
        *identity(),
        owner(),
        col(
            "share_id",
            sa.String(36),
            "挑战来源分享ID，关联share_links.id",
            sa.ForeignKey("share_links.id"),
            index=True,
        ),
        col("question_hash", sa.String(64), "通用题目摘要，用于同题去重和非VIP共享解锁额度", index=True),
        col("question_id", sa.String(36), "题库题目ID；通用挑战题为空", nullable=True),
        col("company_id", sa.String(36), "题库公司ID；通用挑战题为空", nullable=True),
        col(
            "status",
            sa.String(24),
            "统一状态机：IN_PROGRESS作答中、FINISHING复盘中、COMPLETED完成、REPORT_FAILED失败、CANCELLED取消",
            default="IN_PROGRESS",
        ),
        col("max_rounds", sa.Integer, "本次作答轮数上限，包含首问与追问，1至3轮"),
        col("content_encrypted", LongText, "本人的题目、回答及追问密文，不向分享者或其他访客提供"),
        col("report_encrypted", LongText, "六维评分与原文证据密文，仅本人可读", nullable=True),
        col("report_task_id", sa.String(36), "异步复盘任务ID，关联outbox_tasks.id逻辑关联", nullable=True),
        col("completed_at", UTCDateTime(), "挑战完成时间（UTC）", nullable=True),
        comment="分享挑战独立作答，复用三轮追问、证据评分和幂等异步复盘",
        **MYSQL_TABLE_OPTIONS,
    )
    replies = sa.Table(
        "share_replies",
        metadata,
        *identity(),
        col(
            "share_id",
            sa.String(36),
            "求助分享ID，关联share_links.id",
            sa.ForeignKey("share_links.id"),
            index=True,
        ),
        col("visitor_hash", sa.String(64), "提交访客随机标识摘要，用于去重，不提供给其他访客"),
        col("content_encrypted", LongText, "好友建议密文，仅分享人可查阅，不公开展示"),
        sa.UniqueConstraint("share_id", "visitor_hash", name="uq_share_reply"),
        comment="面试求助的好友文字建议，匿名可提交，同一访客每题一条可更新",
        **MYSQL_TABLE_OPTIONS,
    )
    return links, visits, conversions, challenges, replies
