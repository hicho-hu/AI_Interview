"""Versioned local delivery state and cloud ingestion receipts."""

import sqlalchemy as sa

from app.db.types import MYSQL_TABLE_OPTIONS, UTCDateTime


def define(metadata):
    def times():
        return [
            sa.Column("created_at", UTCDateTime(), nullable=False, comment="创建时间，UTC，精度微秒"),
            sa.Column("updated_at", UTCDateTime(), nullable=False, comment="最后更新时间，UTC，精度微秒"),
        ]

    targets = sa.Table(
        "question_sync_targets",
        metadata,
        sa.Column("id", sa.String(36), primary_key=True, comment="本地同步目标UUID，不关联用户账号"),
        sa.Column(
            "endpoint_url", sa.String(1000), nullable=False, comment="云端题库批量接收HTTPS接口地址，不含凭证"
        ),
        sa.Column(
            "destination_hash",
            sa.String(64),
            nullable=False,
            unique=True,
            comment="接收地址与采集客户端编码的SHA256，用于目标去重",
        ),
        sa.Column(
            "client_id", sa.String(80), nullable=False, comment="采集客户端稳定编码，与云端独立接收凭证关联"
        ),
        sa.Column("enabled", sa.Boolean(), nullable=False, comment="是否启用此目标的增量发送"),
        sa.Column(
            "status",
            sa.String(24),
            nullable=False,
            comment="发送状态：IDLE=待同步，SENDING=发送中，RETRYING=失败待重试",
        ),
        sa.Column("lease_token", sa.String(36), comment="本轮发送租约UUID，防止旧执行覆盖新执行"),
        sa.Column("lease_until", UTCDateTime(), comment="发送租约到期时间，UTC，精度微秒"),
        sa.Column("next_attempt_at", UTCDateTime(), comment="下一次发送或重试时间，UTC，精度微秒"),
        sa.Column("last_error", sa.String(100), comment="最近失败的安全错误码，不保存响应正文或凭证"),
        sa.Column(
            "summary_json",
            sa.JSON(),
            nullable=False,
            comment="最近同步摘要JSON，含批次及接收、保留、冲突数量",
        ),
        *times(),
        comment="本地题库云端同步目标、断点及发送租约；凭证仅保存在环境配置",
        **MYSQL_TABLE_OPTIONS,
    )
    states = sa.Table(
        "question_sync_states",
        metadata,
        sa.Column("id", sa.String(36), primary_key=True, comment="本地实体同步确认状态UUID"),
        sa.Column(
            "target_id",
            sa.String(36),
            sa.ForeignKey(targets.c.id),
            nullable=False,
            comment="同步目标UUID，关联question_sync_targets.id",
        ),
        sa.Column(
            "entity_key",
            sa.String(120),
            nullable=False,
            comment="实体稳定键：类型与来源哈希、题目哈希或公司岗位编码",
        ),
        sa.Column(
            "payload_hash",
            sa.String(64),
            nullable=False,
            comment="云端已确认的本地公开实体快照SHA256；确认后才推进",
        ),
        sa.Column(
            "status",
            sa.String(24),
            nullable=False,
            comment="确认结果：APPLIED=已写入，PRESERVED=保留云端已有数据，CONFLICT=云端人工变更冲突",
        ),
        *times(),
        sa.UniqueConstraint("target_id", "entity_key", name="uq_question_sync_state"),
        comment="本地逐实体增量同步确认清单；关联变化也进入快照，不依赖更新时间游标",
        **MYSQL_TABLE_OPTIONS,
    )
    batches = sa.Table(
        "question_sync_batches",
        metadata,
        sa.Column("id", sa.String(36), primary_key=True, comment="本地发送批次UUID，同时作为云端幂等批次号"),
        sa.Column(
            "target_id",
            sa.String(36),
            sa.ForeignKey(targets.c.id),
            nullable=False,
            comment="发送目标UUID，关联question_sync_targets.id",
        ),
        sa.Column(
            "payload_json",
            sa.JSON(),
            nullable=False,
            comment="冻结的题库公开数据批次JSON，不含用户信息、账号或凭证",
        ),
        sa.Column(
            "request_hash",
            sa.String(64),
            nullable=False,
            comment="冻结批次规范JSON的SHA256，云端回执必须一致",
        ),
        sa.Column(
            "status",
            sa.String(16),
            nullable=False,
            comment="批次状态：PENDING=待发送或重试，ACKED=云端已确认",
        ),
        sa.Column("retry_count", sa.Integer(), nullable=False, comment="失败重试次数，单位次"),
        sa.Column("receipt_json", sa.JSON(), comment="云端确认回执JSON，仅记录实体键、结果和计数"),
        *times(),
        sa.Index("ix_question_sync_pending", "target_id", "status", "created_at"),
        comment="本地持久化发送批次；断网或确认丢失时重放同一批次，不重复建题",
        **MYSQL_TABLE_OPTIONS,
    )
    receipts = sa.Table(
        "question_sync_receipts",
        metadata,
        sa.Column("id", sa.String(36), primary_key=True, comment="云端批次回执UUID"),
        sa.Column("client_id", sa.String(80), nullable=False, comment="经过独立凭证认证的采集客户端编码"),
        sa.Column("batch_id", sa.String(36), nullable=False, comment="本地发送批次UUID，同一客户端内唯一"),
        sa.Column(
            "request_hash",
            sa.String(64),
            nullable=False,
            comment="云端接收规范JSON的SHA256，同批次不同内容拒绝",
        ),
        sa.Column(
            "response_json", sa.JSON(), nullable=False, comment="同事务提交的批次回执JSON，重复请求原样返回"
        ),
        *times(),
        sa.UniqueConstraint("client_id", "batch_id", name="uq_question_sync_receipt"),
        comment="云端题库同步幂等回执，按客户端隔离；不包含同步密钥",
        **MYSQL_TABLE_OPTIONS,
    )
    managed = sa.Table(
        "question_sync_entities",
        metadata,
        sa.Column("id", sa.String(36), primary_key=True, comment="云端同步管理实体UUID"),
        sa.Column(
            "entity_key",
            sa.String(120),
            nullable=False,
            unique=True,
            comment="云端实体稳定键；防止多个采集端争抢同一实体",
        ),
        sa.Column(
            "client_id",
            sa.String(80),
            nullable=False,
            comment="首次创建实体的采集客户端编码，为同步管理所有者",
        ),
        sa.Column(
            "remote_hash",
            sa.String(64),
            nullable=False,
            comment="最近应用后云端实体与关联快照SHA256；人工改变后保护不覆盖",
        ),
        *times(),
        comment="云端同步实体归属与乐观冲突基线；已有人工数据不接管",
        **MYSQL_TABLE_OPTIONS,
    )
    return targets, states, batches, receipts, managed
