-- 2026-12-24 小程序六类分享与转化：r7bc630ea21 -> s8cd741fb32。
-- 新增分享快照、独立访问、转化、挑战会话、好友建议五表；全部含中文注释。
-- 不含用户数据或密钥。与Alembic upgrade head二选一；执行前备份。
SET NAMES utf8mb4;

-- Running upgrade r7bc630ea21 -> s8cd741fb32

CREATE TABLE share_links (
    id VARCHAR(36) NOT NULL COMMENT '业务记录ID（UUID）',
    created_at DATETIME(6) NOT NULL COMMENT '创建时间（UTC）',
    updated_at DATETIME(6) NOT NULL COMMENT '更新时间（UTC）',
    user_id BIGINT NOT NULL COMMENT '所属用户数字ID，关联users.id',
    token VARCHAR(32) NOT NULL COMMENT '公开分享凭证，仅用于访问白名单快照；小程序码scene参数',
    scene VARCHAR(20) NOT NULL COMMENT '场景：INVITE邀请、REPORT报告、CHALLENGE同题挑战、BANK题库、ACHIEVEMENT成长、HELP求助',
    source_id VARCHAR(36) COMMENT '私有来源面试或题库ID，仅供owner管理，不返回公开端',
    snapshot_encrypted LONGTEXT NOT NULL COMMENT '用户确认的公开快照密文，不包含简历、公司、原始回答或私有资源地址',
    question_hash VARCHAR(64) COMMENT '通用题目内容摘要，用于跨分享去重及计算非VIP解锁次数',
    status VARCHAR(16) NOT NULL COMMENT '状态：ACTIVE可访问、REVOKED已撤回',
    expires_at DATETIME(6) NOT NULL COMMENT '公开链接有效期（UTC），默认30天',
    PRIMARY KEY (id),
    FOREIGN KEY(user_id) REFERENCES users (id),
    UNIQUE (token)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='小程序六类分享的可撤回、可过期的最小化公开快照' COLLATE utf8mb4_0900_bin;

CREATE INDEX ix_share_links_scene ON share_links (scene);

CREATE INDEX ix_share_links_user_id ON share_links (user_id);

CREATE TABLE share_visits (
    id VARCHAR(36) NOT NULL COMMENT '业务记录ID（UUID）',
    created_at DATETIME(6) NOT NULL COMMENT '创建时间（UTC）',
    updated_at DATETIME(6) NOT NULL COMMENT '更新时间（UTC）',
    share_id VARCHAR(36) NOT NULL COMMENT '访问的分享ID，关联share_links.id',
    visitor_hash VARCHAR(64) NOT NULL COMMENT '客户端随机访客标识的服务端摘要，不采集手机号或设备指纹',
    user_id BIGINT COMMENT '登录后的访问者ID，关联users.id；匿名时为空',
    PRIMARY KEY (id),
    CONSTRAINT uq_share_visitor UNIQUE (share_id, visitor_hash),
    FOREIGN KEY(share_id) REFERENCES share_links (id),
    FOREIGN KEY(user_id) REFERENCES users (id)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='分享独立访问记录；同一分享与匿名标识重复访问不重复计数' COLLATE utf8mb4_0900_bin;

CREATE INDEX ix_share_visits_share_id ON share_visits (share_id);

CREATE INDEX ix_share_visits_user_id ON share_visits (user_id);

CREATE TABLE share_conversions (
    id VARCHAR(36) NOT NULL COMMENT '业务记录ID（UUID）',
    created_at DATETIME(6) NOT NULL COMMENT '创建时间（UTC）',
    updated_at DATETIME(6) NOT NULL COMMENT '更新时间（UTC）',
    share_id VARCHAR(36) NOT NULL COMMENT '归因分享ID，关联share_links.id',
    user_id BIGINT NOT NULL COMMENT '所属用户数字ID，关联users.id',
    event VARCHAR(24) NOT NULL COMMENT '转化：REGISTER新增注册、FIRST_INTERVIEW首次模拟面试、FIRST_PAYMENT首次成功支付',
    resource_id VARCHAR(36) NOT NULL COMMENT '转化对应用户、面试或订单ID，仅管台统计使用',
    PRIMARY KEY (id),
    CONSTRAINT uq_share_conversion UNIQUE (user_id, event),
    FOREIGN KEY(share_id) REFERENCES share_links (id),
    FOREIGN KEY(user_id) REFERENCES users (id)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='服务端核验的七日首次触点转化，同一用户每种转化仅计一次' COLLATE utf8mb4_0900_bin;

CREATE INDEX ix_share_conversions_share_id ON share_conversions (share_id);

CREATE INDEX ix_share_conversions_user_id ON share_conversions (user_id);

CREATE TABLE share_challenges (
    id VARCHAR(36) NOT NULL COMMENT '业务记录ID（UUID）',
    created_at DATETIME(6) NOT NULL COMMENT '创建时间（UTC）',
    updated_at DATETIME(6) NOT NULL COMMENT '更新时间（UTC）',
    user_id BIGINT NOT NULL COMMENT '所属用户数字ID，关联users.id',
    share_id VARCHAR(36) NOT NULL COMMENT '挑战来源分享ID，关联share_links.id',
    question_hash VARCHAR(64) NOT NULL COMMENT '通用题目摘要，用于同题去重和非VIP共享解锁额度',
    question_id VARCHAR(36) COMMENT '题库题目ID；通用挑战题为空',
    company_id VARCHAR(36) COMMENT '题库公司ID；通用挑战题为空',
    status VARCHAR(24) NOT NULL COMMENT '统一状态机：IN_PROGRESS作答中、FINISHING复盘中、COMPLETED完成、REPORT_FAILED失败、CANCELLED取消',
    max_rounds INTEGER NOT NULL COMMENT '本次作答轮数上限，包含首问与追问，1至3轮',
    content_encrypted LONGTEXT NOT NULL COMMENT '本人的题目、回答及追问密文，不向分享者或其他访客提供',
    report_encrypted LONGTEXT COMMENT '六维评分与原文证据密文，仅本人可读',
    report_task_id VARCHAR(36) COMMENT '异步复盘任务ID，关联outbox_tasks.id逻辑关联',
    completed_at DATETIME(6) COMMENT '挑战完成时间（UTC）',
    PRIMARY KEY (id),
    FOREIGN KEY(user_id) REFERENCES users (id),
    FOREIGN KEY(share_id) REFERENCES share_links (id)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='分享挑战独立作答，复用三轮追问、证据评分和幂等异步复盘' COLLATE utf8mb4_0900_bin;

CREATE INDEX ix_share_challenges_question_hash ON share_challenges (question_hash);

CREATE INDEX ix_share_challenges_share_id ON share_challenges (share_id);

CREATE INDEX ix_share_challenges_user_id ON share_challenges (user_id);

CREATE TABLE share_replies (
    id VARCHAR(36) NOT NULL COMMENT '业务记录ID（UUID）',
    created_at DATETIME(6) NOT NULL COMMENT '创建时间（UTC）',
    updated_at DATETIME(6) NOT NULL COMMENT '更新时间（UTC）',
    share_id VARCHAR(36) NOT NULL COMMENT '求助分享ID，关联share_links.id',
    visitor_hash VARCHAR(64) NOT NULL COMMENT '提交访客随机标识摘要，用于去重，不提供给其他访客',
    content_encrypted LONGTEXT NOT NULL COMMENT '好友建议密文，仅分享人可查阅，不公开展示',
    PRIMARY KEY (id),
    CONSTRAINT uq_share_reply UNIQUE (share_id, visitor_hash),
    FOREIGN KEY(share_id) REFERENCES share_links (id)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='面试求助的好友文字建议，匿名可提交，同一访客每题一条可更新' COLLATE utf8mb4_0900_bin;

CREATE INDEX ix_share_replies_share_id ON share_replies (share_id);

UPDATE alembic_version SET version_num='s8cd741fb32' WHERE alembic_version.version_num = 'r7bc630ea21';
