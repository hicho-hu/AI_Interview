-- 2026-11-18 真题实操与VIP权益增量 SQL：i8d2f0a14637 -> j9e3a1b25748。
-- 新增实操会话、规则、解锁与奖励、会员发放表；商品增加VIP天数，媒体关联实操会话。
-- 默认非VIP解锁3题、完成有效模拟面试奖励1次、单题最多3轮；均可由管台配置。
-- 先停止API/Worker/Beat并备份；与alembic upgrade head二选一，执行一次。
SET NAMES utf8mb4;

-- Running upgrade i8d2f0a14637 -> j9e3a1b25748

CREATE TABLE question_practice_rules (
    id VARCHAR(36) NOT NULL COMMENT '业务记录ID（UUID）',
    created_at DATETIME(6) NOT NULL COMMENT '创建时间（UTC）',
    updated_at DATETIME(6) NOT NULL COMMENT '最后更新时间（UTC）',
    version INTEGER NOT NULL COMMENT '规则版本号，每次管台变更递增；会话保存创建时规则快照',
    enabled BOOL NOT NULL COMMENT '是否开放大厂真题实操板块',
    free_question_limit INTEGER NOT NULL COMMENT '非VIP基础可解锁不同题目数，单位道；全账号累计，不按天重置',
    interview_reward INTEGER NOT NULL COMMENT '每完成一次有有效回答的模拟面试奖励解锁次数，单位次；0=不奖励',
    max_rounds INTEGER NOT NULL COMMENT '单题总作答轮数，包含首问及追问；1至3轮',
    vip_all_questions BOOL NOT NULL COMMENT '有效VIP是否可以解锁全部已发布真题',
    voice_enabled BOOL NOT NULL COMMENT '是否开放真题语音作答及转写',
    PRIMARY KEY (id),
    CONSTRAINT ck_practice_rules_limits CHECK (free_question_limit >= 0 AND interview_reward >= 0 AND max_rounds BETWEEN 1 AND 3)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='大厂真题实操全局规则；固定default记录，由管台维护且写入审计' COLLATE utf8mb4_0900_bin;

CREATE TABLE membership_grants (
    id VARCHAR(36) NOT NULL COMMENT '业务记录ID（UUID）',
    created_at DATETIME(6) NOT NULL COMMENT '创建时间（UTC）',
    updated_at DATETIME(6) NOT NULL COMMENT '最后更新时间（UTC）',
    user_id BIGINT NOT NULL COMMENT '所属用户数字ID，关联users.id；从10000000开始',
    level VARCHAR(16) NOT NULL COMMENT '会员等级：VIP；普通用户无有效会员发放记录',
    days INTEGER NOT NULL COMMENT '发放VIP有效天数，单位天；同用户按发放时间顺序叠加',
    source_key VARCHAR(120) NOT NULL COMMENT '发放幂等键，订单使用order:订单ID，人工使用admin:请求ID',
    order_id VARCHAR(36) COMMENT '购买来源订单ID，关联orders.id；人工发放为空',
    status VARCHAR(16) NOT NULL COMMENT '会员发放状态：ACTIVE=有效发放，REVOKED=已撤销；退款撤销后重算到期时间',
    PRIMARY KEY (id),
    CONSTRAINT ck_membership_days_positive CHECK (days > 0),
    FOREIGN KEY(user_id) REFERENCES users (id),
    UNIQUE (source_key),
    FOREIGN KEY(order_id) REFERENCES orders (id)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='VIP权益发放明细；按未撤销记录计算有效期，退款只撤销对应订单权益' COLLATE utf8mb4_0900_bin;

CREATE INDEX ix_membership_grants_user_id ON membership_grants (user_id);

CREATE TABLE question_unlock_rewards (
    id VARCHAR(36) NOT NULL COMMENT '业务记录ID（UUID）',
    created_at DATETIME(6) NOT NULL COMMENT '创建时间（UTC）',
    updated_at DATETIME(6) NOT NULL COMMENT '最后更新时间（UTC）',
    user_id BIGINT NOT NULL COMMENT '所属用户数字ID，关联users.id；从10000000开始',
    interview_id VARCHAR(36) NOT NULL COMMENT '奖励来源模拟面试ID，关联interviews.id；每场只奖励一次，取消及无回答不奖励',
    quantity INTEGER NOT NULL COMMENT '本次奖励可解锁不同题目的次数，单位次',
    rule_version INTEGER NOT NULL COMMENT '发放时适用的实操规则版本号',
    PRIMARY KEY (id),
    CONSTRAINT ck_question_reward_positive CHECK (quantity > 0),
    FOREIGN KEY(user_id) REFERENCES users (id),
    UNIQUE (interview_id),
    FOREIGN KEY(interview_id) REFERENCES interviews (id)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='完成模拟面试获得的真题解锁奖励；报告重试或重新生成不会重复奖励' COLLATE utf8mb4_0900_bin;

CREATE INDEX ix_question_unlock_rewards_user_id ON question_unlock_rewards (user_id);

CREATE TABLE question_unlocks (
    id VARCHAR(36) NOT NULL COMMENT '业务记录ID（UUID）',
    created_at DATETIME(6) NOT NULL COMMENT '创建时间（UTC）',
    updated_at DATETIME(6) NOT NULL COMMENT '最后更新时间（UTC）',
    user_id BIGINT NOT NULL COMMENT '所属用户数字ID，关联users.id；从10000000开始',
    question_id VARCHAR(36) NOT NULL COMMENT '永久解锁题目ID，关联question_items.id；同题复练不重复消耗',
    PRIMARY KEY (id),
    CONSTRAINT uq_question_unlock_owner_question UNIQUE (user_id, question_id),
    FOREIGN KEY(user_id) REFERENCES users (id),
    FOREIGN KEY(question_id) REFERENCES question_items (id)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='非VIP使用基础额度或奖励解锁的题目；VIP会话不自动生成永久解锁记录' COLLATE utf8mb4_0900_bin;

CREATE INDEX ix_question_unlocks_user_id ON question_unlocks (user_id);

CREATE TABLE question_practice_sessions (
    id VARCHAR(36) NOT NULL COMMENT '业务记录ID（UUID）',
    created_at DATETIME(6) NOT NULL COMMENT '创建时间（UTC）',
    updated_at DATETIME(6) NOT NULL COMMENT '最后更新时间（UTC）',
    user_id BIGINT NOT NULL COMMENT '所属用户数字ID，关联users.id；从10000000开始',
    question_id VARCHAR(36) NOT NULL COMMENT '练习题目ID，关联question_items.id',
    company_id VARCHAR(36) NOT NULL COMMENT '本次选择的公司ID，关联interview_companies.id；必须存在已核验题目关联',
    status VARCHAR(24) NOT NULL COMMENT '会话状态：IN_PROGRESS=作答中，FINISHING=评分中，COMPLETED=已评分，CANCELLED=已清除；统一状态机迁移',
    max_rounds INTEGER NOT NULL COMMENT '创建时规则快照的最多总作答轮数，包含首问；1至3轮',
    rule_version INTEGER NOT NULL COMMENT '创建会话时适用的实操规则版本号',
    content_encrypted LONGTEXT NOT NULL COMMENT '加密会话快照，包含题目、逐轮问题及回答、语音转写缓存；仅所属用户可访问',
    report_encrypted LONGTEXT COMMENT '加密单题多维评分、回答证据、优缺点与训练建议；完成前为空',
    completed_at DATETIME(6) COMMENT '完成评分时间（UTC）；未完成为空',
    PRIMARY KEY (id),
    CONSTRAINT ck_practice_session_rounds CHECK (max_rounds BETWEEN 1 AND 3),
    FOREIGN KEY(user_id) REFERENCES users (id),
    FOREIGN KEY(question_id) REFERENCES question_items (id),
    FOREIGN KEY(company_id) REFERENCES interview_companies (id)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='按公司选择的单题实操会话；支持文字及语音、最多三轮作答、独立评分' COLLATE utf8mb4_0900_bin;

CREATE INDEX ix_question_practice_sessions_user_id ON question_practice_sessions (user_id);

CREATE INDEX ix_practice_owner_question ON question_practice_sessions (user_id, question_id, status);

INSERT INTO question_practice_rules (id, created_at, updated_at, version, enabled, free_question_limit, interview_reward, max_rounds, vip_all_questions, voice_enabled) VALUES ('default', '2026-11-18 00:00:00', '2026-11-18 00:00:00', 1, true, 3, 1, 3, true, true);

ALTER TABLE product_skus ADD COLUMN vip_days INTEGER NOT NULL COMMENT '购买商品后发放的VIP有效天数，单位天；0=不含VIP，按订单快照发放' DEFAULT '0';

ALTER TABLE media_assets ADD COLUMN practice_session_id VARCHAR(36) COMMENT '真题练习录音所属作答会话ID，关联question_practice_sessions.id；其他媒体为空';

ALTER TABLE media_assets ADD CONSTRAINT fk_media_practice_session FOREIGN KEY(practice_session_id) REFERENCES question_practice_sessions (id);

UPDATE alembic_version SET version_num='j9e3a1b25748' WHERE alembic_version.version_num = 'i8d2f0a14637';
