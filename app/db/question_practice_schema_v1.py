"""Frozen schema for question practice, configurable unlocks and VIP grants."""

from datetime import datetime, timezone

import sqlalchemy as sa

from app.core.security import new_id, utcnow
from app.db.types import MYSQL_TABLE_OPTIONS, LongText, UserId, UTCDateTime

REVISION = "j9e3a1b25748"


def vip_days_column():
    return sa.Column(
        "vip_days",
        sa.Integer,
        nullable=False,
        server_default="0",
        default=0,
        comment="购买商品后发放的VIP有效天数，单位天；0=不含VIP，按订单快照发放",
    )


def practice_media_column(with_fk=True):
    constraints = (
        [sa.ForeignKey("question_practice_sessions.id", name="fk_media_practice_session")] if with_fk else []
    )
    return sa.Column(
        "practice_session_id",
        sa.String(36),
        *constraints,
        nullable=True,
        comment="真题练习录音所属作答会话ID，关联question_practice_sessions.id；其他媒体为空",
    )


def define(metadata):
    def identity():
        return [
            sa.Column("id", sa.String(36), primary_key=True, default=new_id, comment="业务记录ID（UUID）"),
            sa.Column("created_at", UTCDateTime(), nullable=False, default=utcnow, comment="创建时间（UTC）"),
            sa.Column(
                "updated_at",
                UTCDateTime(),
                nullable=False,
                default=utcnow,
                onupdate=utcnow,
                comment="最后更新时间（UTC）",
            ),
        ]

    def owner():
        return sa.Column(
            "user_id",
            UserId(),
            sa.ForeignKey("users.id"),
            nullable=False,
            index=True,
            comment="所属用户数字ID，关联users.id；从10000000开始",
        )

    rules = sa.Table(
        "question_practice_rules",
        metadata,
        *identity(),
        sa.Column(
            "version",
            sa.Integer,
            nullable=False,
            comment="规则版本号，每次管台变更递增；会话保存创建时规则快照",
        ),
        sa.Column("enabled", sa.Boolean, nullable=False, comment="是否开放大厂真题实操板块"),
        sa.Column(
            "free_question_limit",
            sa.Integer,
            nullable=False,
            comment="非VIP基础可解锁不同题目数，单位道；全账号累计，不按天重置",
        ),
        sa.Column(
            "interview_reward",
            sa.Integer,
            nullable=False,
            comment="每完成一次有有效回答的模拟面试奖励解锁次数，单位次；0=不奖励",
        ),
        sa.Column("max_rounds", sa.Integer, nullable=False, comment="单题总作答轮数，包含首问及追问；1至3轮"),
        sa.Column(
            "vip_all_questions", sa.Boolean, nullable=False, comment="有效VIP是否可以解锁全部已发布真题"
        ),
        sa.Column("voice_enabled", sa.Boolean, nullable=False, comment="是否开放真题语音作答及转写"),
        sa.CheckConstraint(
            "free_question_limit >= 0 AND interview_reward >= 0 AND max_rounds BETWEEN 1 AND 3",
            name="ck_practice_rules_limits",
        ),
        comment="大厂真题实操全局规则；固定default记录，由管台维护且写入审计",
        **MYSQL_TABLE_OPTIONS,
    )
    grants = sa.Table(
        "membership_grants",
        metadata,
        *identity(),
        owner(),
        sa.Column(
            "level", sa.String(16), nullable=False, comment="会员等级：VIP；普通用户无有效会员发放记录"
        ),
        sa.Column(
            "days", sa.Integer, nullable=False, comment="发放VIP有效天数，单位天；同用户按发放时间顺序叠加"
        ),
        sa.Column(
            "source_key",
            sa.String(120),
            nullable=False,
            unique=True,
            comment="发放幂等键，订单使用order:订单ID，人工使用admin:请求ID",
        ),
        sa.Column(
            "order_id",
            sa.String(36),
            sa.ForeignKey("orders.id"),
            nullable=True,
            comment="购买来源订单ID，关联orders.id；人工发放为空",
        ),
        sa.Column(
            "status",
            sa.String(16),
            nullable=False,
            comment="会员发放状态：ACTIVE=有效发放，REVOKED=已撤销；退款撤销后重算到期时间",
        ),
        sa.CheckConstraint("days > 0", name="ck_membership_days_positive"),
        comment="VIP权益发放明细；按未撤销记录计算有效期，退款只撤销对应订单权益",
        **MYSQL_TABLE_OPTIONS,
    )
    rewards = sa.Table(
        "question_unlock_rewards",
        metadata,
        *identity(),
        owner(),
        sa.Column(
            "interview_id",
            sa.String(36),
            sa.ForeignKey("interviews.id"),
            nullable=False,
            unique=True,
            comment="奖励来源模拟面试ID，关联interviews.id；每场只奖励一次，取消及无回答不奖励",
        ),
        sa.Column("quantity", sa.Integer, nullable=False, comment="本次奖励可解锁不同题目的次数，单位次"),
        sa.Column("rule_version", sa.Integer, nullable=False, comment="发放时适用的实操规则版本号"),
        sa.CheckConstraint("quantity > 0", name="ck_question_reward_positive"),
        comment="完成模拟面试获得的真题解锁奖励；报告重试或重新生成不会重复奖励",
        **MYSQL_TABLE_OPTIONS,
    )
    unlocks = sa.Table(
        "question_unlocks",
        metadata,
        *identity(),
        owner(),
        sa.Column(
            "question_id",
            sa.String(36),
            sa.ForeignKey("question_items.id"),
            nullable=False,
            comment="永久解锁题目ID，关联question_items.id；同题复练不重复消耗",
        ),
        sa.UniqueConstraint("user_id", "question_id", name="uq_question_unlock_owner_question"),
        comment="非VIP使用基础额度或奖励解锁的题目；VIP会话不自动生成永久解锁记录",
        **MYSQL_TABLE_OPTIONS,
    )
    sessions = sa.Table(
        "question_practice_sessions",
        metadata,
        *identity(),
        owner(),
        sa.Column(
            "question_id",
            sa.String(36),
            sa.ForeignKey("question_items.id"),
            nullable=False,
            comment="练习题目ID，关联question_items.id",
        ),
        sa.Column(
            "company_id",
            sa.String(36),
            sa.ForeignKey("interview_companies.id"),
            nullable=False,
            comment="本次选择的公司ID，关联interview_companies.id；必须存在已核验题目关联",
        ),
        sa.Column(
            "status",
            sa.String(24),
            nullable=False,
            comment="会话状态：IN_PROGRESS=作答中，FINISHING=评分中，COMPLETED=已评分，CANCELLED=已清除；统一状态机迁移",
        ),
        sa.Column(
            "max_rounds",
            sa.Integer,
            nullable=False,
            comment="创建时规则快照的最多总作答轮数，包含首问；1至3轮",
        ),
        sa.Column("rule_version", sa.Integer, nullable=False, comment="创建会话时适用的实操规则版本号"),
        sa.Column(
            "content_encrypted",
            LongText,
            nullable=False,
            comment="加密会话快照，包含题目、逐轮问题及回答、语音转写缓存；仅所属用户可访问",
        ),
        sa.Column(
            "report_encrypted",
            LongText,
            nullable=True,
            comment="加密单题多维评分、回答证据、优缺点与训练建议；完成前为空",
        ),
        sa.Column("completed_at", UTCDateTime(), nullable=True, comment="完成评分时间（UTC）；未完成为空"),
        sa.CheckConstraint("max_rounds BETWEEN 1 AND 3", name="ck_practice_session_rounds"),
        sa.Index("ix_practice_owner_question", "user_id", "question_id", "status"),
        comment="按公司选择的单题实操会话；支持文字及语音、最多三轮作答、独立评分",
        **MYSQL_TABLE_OPTIONS,
    )
    return [rules, grants, rewards, unlocks, sessions]


def default_rules():
    date = datetime(2026, 11, 18, tzinfo=timezone.utc)
    return dict(
        id="default",
        version=1,
        enabled=True,
        free_question_limit=3,
        interview_reward=1,
        max_rounds=3,
        vip_all_questions=True,
        voice_enabled=True,
        created_at=date,
        updated_at=date,
    )
