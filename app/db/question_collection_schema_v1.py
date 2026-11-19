"""Persistent system collection goal, schedules and lease state."""

import sqlalchemy as sa

from app.core.security import utcnow
from app.db.types import MYSQL_TABLE_OPTIONS, UTCDateTime


def define(metadata):
    return sa.Table("question_collection_jobs", metadata,
        sa.Column("id", sa.String(40), primary_key=True, comment="系统采集计划标识，如big-tech-cn；非用户私有资源"),
        sa.Column("enabled", sa.Boolean, nullable=False, default=False, comment="是否启用定时采集；达到目标后自动关闭"),
        sa.Column("interval_seconds", sa.Integer, nullable=False, default=300, comment="两轮采集启动间隔，单位秒；默认300秒即5分钟"),
        sa.Column("target_count", sa.Integer, nullable=False, default=5001, comment="停止采集的去重有效中文大厂题目总数，单位道；默认5001"),
        sa.Column("company_codes_json", sa.JSON, nullable=False, default=list, comment="目标公司编码数组，关联interview_companies.code；仅有明确公司关联的题目计数"),
        sa.Column("status", sa.String(24), nullable=False, default="WAITING", comment="计划状态：WAITING=等待，RUNNING=采集中，TARGET_REACHED=已达目标，DISABLED=未启用"),
        sa.Column("last_count", sa.Integer, nullable=False, default=0, comment="最近统计的有效题目数量，单位道；不重复计算多公司关联"),
        sa.Column("discovery_cursor", sa.Integer, nullable=False, default=0, comment="开源来源自动发现游标，用于轮换检索词与页码，避免重复停留在首页"),
        sa.Column("batch_sources", sa.Integer, nullable=False, default=3, comment="每轮最多处理的数据源数量，单位个；控制负载与运行时间"),
        sa.Column("discovery_enabled", sa.Boolean, nullable=False, default=True, comment="是否自动发现并登记具有允许许可证的公开中文面经仓库"),
        sa.Column("lease_token", sa.String(36), nullable=True, comment="本轮执行租约令牌UUID；防止旧执行实例覆盖新一轮状态"),
        sa.Column("lease_until", UTCDateTime(), nullable=True, comment="本轮执行租约到期时间UTC；异常退出后可重新接管"),
        sa.Column("last_started_at", UTCDateTime(), nullable=True, comment="最近一轮启动时间UTC"),
        sa.Column("last_finished_at", UTCDateTime(), nullable=True, comment="最近一轮结束时间UTC"),
        sa.Column("next_run_at", UTCDateTime(), nullable=True, comment="下一轮允许启动时间UTC"),
        sa.Column("summary_json", sa.JSON, nullable=False, default=dict, comment="最近运行摘要JSON，含新增数、语言过滤数、来源运行结果和历史英文下线数"),
        sa.Column("last_error", sa.String(1000), nullable=True, comment="最近一轮的错误摘要；不含凭证与用户私人数据"),
        sa.Column("created_at", UTCDateTime(), nullable=False, default=utcnow, comment="计划创建时间UTC"),
        sa.Column("updated_at", UTCDateTime(), nullable=False, default=utcnow, onupdate=utcnow, comment="计划最后更新时间UTC"),
        sa.CheckConstraint("interval_seconds >= 60 AND target_count > 0 AND batch_sources BETWEEN 1 AND 30", name="ck_collection_job_limits"),
        comment="中文大厂面试题持续采集计划，持久化定时规则、去重目标、进度与防重入租约；题目仍按原审核规则发布", **MYSQL_TABLE_OPTIONS)
