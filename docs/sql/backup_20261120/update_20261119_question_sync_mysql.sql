-- 题库本地入库后增量同步云端：l1a5c3d47960 -> m2b6d4e58a71。
-- 新增本地目标/确认/发送批次，以及云端回执/人工修改保护基线，共5表。
-- 本地与云端都执行此迁移；不修改既有题库或用户数据，不含同步密钥。
-- 与Alembic upgrade head二选一；MySQL DDL隐式提交，先备份。
SET NAMES utf8mb4;

-- Running upgrade l1a5c3d47960 -> m2b6d4e58a71

CREATE TABLE question_sync_targets (
    id VARCHAR(36) NOT NULL COMMENT '本地同步目标UUID，不关联用户账号',
    endpoint_url VARCHAR(1000) NOT NULL COMMENT '云端题库批量接收HTTPS接口地址，不含凭证',
    destination_hash VARCHAR(64) NOT NULL COMMENT '接收地址与采集客户端编码的SHA256，用于目标去重',
    client_id VARCHAR(80) NOT NULL COMMENT '采集客户端稳定编码，与云端独立接收凭证关联',
    enabled BOOL NOT NULL COMMENT '是否启用此目标的增量发送',
    status VARCHAR(24) NOT NULL COMMENT '发送状态：IDLE=待同步，SENDING=发送中，RETRYING=失败待重试',
    lease_token VARCHAR(36) COMMENT '本轮发送租约UUID，防止旧执行覆盖新执行',
    lease_until DATETIME(6) COMMENT '发送租约到期时间，UTC，精度微秒',
    next_attempt_at DATETIME(6) COMMENT '下一次发送或重试时间，UTC，精度微秒',
    last_error VARCHAR(100) COMMENT '最近失败的安全错误码，不保存响应正文或凭证',
    summary_json JSON NOT NULL COMMENT '最近同步摘要JSON，含批次及接收、保留、冲突数量',
    created_at DATETIME(6) NOT NULL COMMENT '创建时间，UTC，精度微秒',
    updated_at DATETIME(6) NOT NULL COMMENT '最后更新时间，UTC，精度微秒',
    PRIMARY KEY (id),
    UNIQUE (destination_hash)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='本地题库云端同步目标、断点及发送租约；凭证仅保存在环境配置' COLLATE utf8mb4_0900_bin;

CREATE TABLE question_sync_receipts (
    id VARCHAR(36) NOT NULL COMMENT '云端批次回执UUID',
    client_id VARCHAR(80) NOT NULL COMMENT '经过独立凭证认证的采集客户端编码',
    batch_id VARCHAR(36) NOT NULL COMMENT '本地发送批次UUID，同一客户端内唯一',
    request_hash VARCHAR(64) NOT NULL COMMENT '云端接收规范JSON的SHA256，同批次不同内容拒绝',
    response_json JSON NOT NULL COMMENT '同事务提交的批次回执JSON，重复请求原样返回',
    created_at DATETIME(6) NOT NULL COMMENT '创建时间，UTC，精度微秒',
    updated_at DATETIME(6) NOT NULL COMMENT '最后更新时间，UTC，精度微秒',
    PRIMARY KEY (id),
    CONSTRAINT uq_question_sync_receipt UNIQUE (client_id, batch_id)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='云端题库同步幂等回执，按客户端隔离；不包含同步密钥' COLLATE utf8mb4_0900_bin;

CREATE TABLE question_sync_entities (
    id VARCHAR(36) NOT NULL COMMENT '云端同步管理实体UUID',
    entity_key VARCHAR(120) NOT NULL COMMENT '云端实体稳定键；防止多个采集端争抢同一实体',
    client_id VARCHAR(80) NOT NULL COMMENT '首次创建实体的采集客户端编码，为同步管理所有者',
    remote_hash VARCHAR(64) NOT NULL COMMENT '最近应用后云端实体与关联快照SHA256；人工改变后保护不覆盖',
    created_at DATETIME(6) NOT NULL COMMENT '创建时间，UTC，精度微秒',
    updated_at DATETIME(6) NOT NULL COMMENT '最后更新时间，UTC，精度微秒',
    PRIMARY KEY (id),
    UNIQUE (entity_key)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='云端同步实体归属与乐观冲突基线；已有人工数据不接管' COLLATE utf8mb4_0900_bin;

CREATE TABLE question_sync_states (
    id VARCHAR(36) NOT NULL COMMENT '本地实体同步确认状态UUID',
    target_id VARCHAR(36) NOT NULL COMMENT '同步目标UUID，关联question_sync_targets.id',
    entity_key VARCHAR(120) NOT NULL COMMENT '实体稳定键：类型与来源哈希、题目哈希或公司岗位编码',
    payload_hash VARCHAR(64) NOT NULL COMMENT '云端已确认的本地公开实体快照SHA256；确认后才推进',
    status VARCHAR(24) NOT NULL COMMENT '确认结果：APPLIED=已写入，PRESERVED=保留云端已有数据，CONFLICT=云端人工变更冲突',
    created_at DATETIME(6) NOT NULL COMMENT '创建时间，UTC，精度微秒',
    updated_at DATETIME(6) NOT NULL COMMENT '最后更新时间，UTC，精度微秒',
    PRIMARY KEY (id),
    CONSTRAINT uq_question_sync_state UNIQUE (target_id, entity_key),
    FOREIGN KEY(target_id) REFERENCES question_sync_targets (id)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='本地逐实体增量同步确认清单；关联变化也进入快照，不依赖更新时间游标' COLLATE utf8mb4_0900_bin;

CREATE TABLE question_sync_batches (
    id VARCHAR(36) NOT NULL COMMENT '本地发送批次UUID，同时作为云端幂等批次号',
    target_id VARCHAR(36) NOT NULL COMMENT '发送目标UUID，关联question_sync_targets.id',
    payload_json JSON NOT NULL COMMENT '冻结的题库公开数据批次JSON，不含用户信息、账号或凭证',
    request_hash VARCHAR(64) NOT NULL COMMENT '冻结批次规范JSON的SHA256，云端回执必须一致',
    status VARCHAR(16) NOT NULL COMMENT '批次状态：PENDING=待发送或重试，ACKED=云端已确认',
    retry_count INTEGER NOT NULL COMMENT '失败重试次数，单位次',
    receipt_json JSON COMMENT '云端确认回执JSON，仅记录实体键、结果和计数',
    created_at DATETIME(6) NOT NULL COMMENT '创建时间，UTC，精度微秒',
    updated_at DATETIME(6) NOT NULL COMMENT '最后更新时间，UTC，精度微秒',
    PRIMARY KEY (id),
    FOREIGN KEY(target_id) REFERENCES question_sync_targets (id)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='本地持久化发送批次；断网或确认丢失时重放同一批次，不重复建题' COLLATE utf8mb4_0900_bin;

CREATE INDEX ix_question_sync_pending ON question_sync_batches (target_id, status, created_at);

UPDATE alembic_version SET version_num='m2b6d4e58a71' WHERE alembic_version.version_num = 'l1a5c3d47960';
