-- 2026-11-19 本轮开发数据库更新备份（含 11 月 18 日连续开发的变更）
-- 数据库：MySQL 8.4 / InnoDB / utf8mb4；时间统一 UTC。
-- 起始版本：i8d2f0a14637（已有公司与岗位题库）；目标版本：l1a5c3d47960。
-- 本文件与 alembic upgrade head 二选一；仅适用起始版本，执行一次。
-- 本地库已执行这些变更，本文件供备份与其他环境升级使用，请勿在本地重复运行。
-- 包含：VIP与真题实操；异步复盘与体验反馈；五分钟采集计划；VIP月卡；本地英文题下线。
-- 不含用户资料、简历、音视频、密码或令牌。英文题记录ID是本地快照，异库可能不匹配。
-- 执行前备份目标库并暂停写入；MySQL DDL 隐式提交，不能用 ROLLBACK 撤销建表/改表。
-- 使用 mysql 批处理默认遇错停止模式，不要添加 --force。
SET NAMES utf8mb4;
CREATE TEMPORARY TABLE _ai_20261119_version_guard (
  version_ok TINYINT NOT NULL CHECK (version_ok=1)
);
INSERT INTO _ai_20261119_version_guard
SELECT IF(COUNT(*)=1 AND MIN(version_num)='i8d2f0a14637',1,0) FROM alembic_version;
DROP TEMPORARY TABLE _ai_20261119_version_guard;


-- ==================== 1. update_20261118_question_practice_vip_mysql.sql ====================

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


-- ==================== 2. update_20261118_practice_reports_feedback_mysql.sql ====================

-- 2026-11-18 真题复盘后台任务与五星体验评价：j9e3a1b25748 -> k0f4b2c36859。
-- 新增体验评价表与实操复盘任务关联，既有回答和报告保留。
-- 执行前停止API/Worker/Beat并备份；与alembic upgrade head二选一，执行一次。
SET NAMES utf8mb4;

-- Running upgrade j9e3a1b25748 -> k0f4b2c36859

CREATE TABLE experience_feedback (
    id VARCHAR(36) NOT NULL COMMENT '面试体验评价ID（UUID）',
    user_id BIGINT NOT NULL COMMENT '评价所属用户数字ID，关联users.id；仅面试本人可提交及修改',
    interview_id VARCHAR(36) COMMENT '模拟面试ID，关联interviews.id；与practice_session_id二选一，每场仅一份评价',
    practice_session_id VARCHAR(36) COMMENT '单题实操作答会话ID，关联question_practice_sessions.id；再次作答按新会话独立评价',
    question_quality INTEGER NOT NULL COMMENT '题目质量星级：1星最低、5星最高；用户主观体验评价，不参与AI能力评分',
    followup_experience INTEGER NOT NULL COMMENT '追问体验星级：1星最低、5星最高；用户主观体验评价，不参与AI能力评分',
    pacing INTEGER NOT NULL COMMENT '节奏安排星级：1星最低、5星最高；用户主观体验评价，不参与AI能力评分',
    interaction INTEGER NOT NULL COMMENT '交互流畅度星级：1星最低、5星最高；用户主观体验评价，不参与AI能力评分',
    overall INTEGER NOT NULL COMMENT '整体满意度星级：1星最低、5星最高；用户主观体验评价，不参与AI能力评分',
    comment_encrypted LONGTEXT COMMENT '加密的用户补充建议；选填，最多1000字符；仅本人及有反馈权限的管理员可读',
    created_at DATETIME(6) NOT NULL COMMENT '首次提交评价时间（UTC）',
    updated_at DATETIME(6) NOT NULL COMMENT '最后修改评价时间（UTC）',
    PRIMARY KEY (id),
    CONSTRAINT ck_experience_one_resource CHECK ((interview_id IS NOT NULL AND practice_session_id IS NULL) OR (interview_id IS NULL AND practice_session_id IS NOT NULL)),
    CONSTRAINT ck_experience_question_quality_stars CHECK (question_quality BETWEEN 1 AND 5),
    CONSTRAINT ck_experience_followup_experience_stars CHECK (followup_experience BETWEEN 1 AND 5),
    CONSTRAINT ck_experience_pacing_stars CHECK (pacing BETWEEN 1 AND 5),
    CONSTRAINT ck_experience_interaction_stars CHECK (interaction BETWEEN 1 AND 5),
    CONSTRAINT ck_experience_overall_stars CHECK (overall BETWEEN 1 AND 5),
    FOREIGN KEY(user_id) REFERENCES users (id),
    UNIQUE (interview_id),
    FOREIGN KEY(interview_id) REFERENCES interviews (id),
    UNIQUE (practice_session_id),
    FOREIGN KEY(practice_session_id) REFERENCES question_practice_sessions (id)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='用户提交的五维1至5星面试体验评价，覆盖模拟面试及单题实操；与AI复盘评分分离，支持幂等修改' COLLATE utf8mb4_0900_bin;

CREATE INDEX ix_experience_feedback_user_id ON experience_feedback (user_id);

ALTER TABLE question_practice_sessions ADD COLUMN report_task_id VARCHAR(36) COMMENT '当前单题复盘生成任务ID，关联outbox_events.id；重试沿用任务，重新生成创建新任务';

ALTER TABLE question_practice_sessions ADD CONSTRAINT fk_practice_report_task FOREIGN KEY(report_task_id) REFERENCES outbox_events (id);

ALTER TABLE question_practice_sessions MODIFY status VARCHAR(24) NOT NULL COMMENT '会话状态：IN_PROGRESS=作答中，FINISHING=后台生成复盘，REPORT_FAILED=复盘失败可重试，COMPLETED=已评分，CANCELLED=已清除；统一状态机迁移';

UPDATE alembic_version SET version_num='k0f4b2c36859' WHERE alembic_version.version_num = 'j9e3a1b25748';


-- ==================== 3. update_20261118_question_collection_mysql.sql ====================

-- 2026-11-18 中文大厂题五分钟采集计划：k0f4b2c36859 -> l1a5c3d47960。
-- 新增持久化目标、进度及租约；题目来源、正文及人工审核规则不变。
-- 与Alembic升级二选一；配置启用使用python -m scripts.collect_questions start。
SET NAMES utf8mb4;

-- Running upgrade k0f4b2c36859 -> l1a5c3d47960

CREATE TABLE question_collection_jobs (
    id VARCHAR(40) NOT NULL COMMENT '系统采集计划标识，如big-tech-cn；非用户私有资源',
    enabled BOOL NOT NULL COMMENT '是否启用定时采集；达到目标后自动关闭',
    interval_seconds INTEGER NOT NULL COMMENT '两轮采集启动间隔，单位秒；默认300秒即5分钟',
    target_count INTEGER NOT NULL COMMENT '停止采集的去重有效中文大厂题目总数，单位道；默认5001',
    company_codes_json JSON NOT NULL COMMENT '目标公司编码数组，关联interview_companies.code；仅有明确公司关联的题目计数',
    status VARCHAR(24) NOT NULL COMMENT '计划状态：WAITING=等待，RUNNING=采集中，TARGET_REACHED=已达目标，DISABLED=未启用',
    last_count INTEGER NOT NULL COMMENT '最近统计的有效题目数量，单位道；不重复计算多公司关联',
    discovery_cursor INTEGER NOT NULL COMMENT '开源来源自动发现游标，用于轮换检索词与页码，避免重复停留在首页',
    batch_sources INTEGER NOT NULL COMMENT '每轮最多处理的数据源数量，单位个；控制负载与运行时间',
    discovery_enabled BOOL NOT NULL COMMENT '是否自动发现并登记具有允许许可证的公开中文面经仓库',
    lease_token VARCHAR(36) COMMENT '本轮执行租约令牌UUID；防止旧执行实例覆盖新一轮状态',
    lease_until DATETIME(6) COMMENT '本轮执行租约到期时间UTC；异常退出后可重新接管',
    last_started_at DATETIME(6) COMMENT '最近一轮启动时间UTC',
    last_finished_at DATETIME(6) COMMENT '最近一轮结束时间UTC',
    next_run_at DATETIME(6) COMMENT '下一轮允许启动时间UTC',
    summary_json JSON NOT NULL COMMENT '最近运行摘要JSON，含新增数、语言过滤数、来源运行结果和历史英文下线数',
    last_error VARCHAR(1000) COMMENT '最近一轮的错误摘要；不含凭证与用户私人数据',
    created_at DATETIME(6) NOT NULL COMMENT '计划创建时间UTC',
    updated_at DATETIME(6) NOT NULL COMMENT '计划最后更新时间UTC',
    PRIMARY KEY (id),
    CONSTRAINT ck_collection_job_limits CHECK (interval_seconds >= 60 AND target_count > 0 AND batch_sources BETWEEN 1 AND 30)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='中文大厂面试题持续采集计划，持久化定时规则、去重目标、进度与防重入租约；题目仍按原审核规则发布' COLLATE utf8mb4_0900_bin;

UPDATE alembic_version SET version_num='l1a5c3d47960' WHERE alembic_version.version_num = 'k0f4b2c36859';


-- 初始启用采集计划；已有配置、进度与租约不覆盖。新增题目仍走审核流程。
INSERT INTO question_collection_jobs (
 id,enabled,interval_seconds,target_count,company_codes_json,status,last_count,
 discovery_cursor,batch_sources,discovery_enabled,summary_json,created_at,updated_at,next_run_at
)
SELECT 'big-tech-cn',TRUE,300,5001,
 JSON_ARRAY('ALIBABA','TENCENT','BYTEDANCE','BAIDU','JD','HUAWEI','MEITUAN'),
 'WAITING',0,0,3,TRUE,JSON_OBJECT(),UTC_TIMESTAMP(6),UTC_TIMESTAMP(6),UTC_TIMESTAMP(6)
WHERE NOT EXISTS (SELECT 1 FROM question_collection_jobs WHERE id='big-tech-cn');
UPDATE question_sources
SET include_json=JSON_SET(COALESCE(include_json,JSON_OBJECT()),'$.transport','git','$.require_company',TRUE),
 updated_at=UTC_TIMESTAMP(6)
WHERE enabled=TRUE AND source_type='GITHUB' AND permission_status='OPEN_LICENSE';


-- ==================== 4. seed_20261118_vip_product_mysql.sql ====================

-- VIP月卡初始配置：59.90元/30天；可在管台修改版本后重新上架。
-- 前置：j9e3a1b25748迁移完成且已有ACTIVE超级管理员。
-- 不修改现有套餐、订单、用户权益或已存在的VIP_MONTHLY配置；可重复执行。
SET NAMES utf8mb4;
INSERT INTO product_skus (id, created_at, updated_at, code, version, name, kind, amount_minor,
    original_minor, credits, validity_days, currency, description, status, created_by,
    published_at, interview_credits, vip_days)
SELECT UUID(), UTC_TIMESTAMP(6), UTC_TIMESTAMP(6), 'VIP_MONTHLY', 1, 'VIP月卡', 'MONTH', 5990,
    5990, 0, 30, 'CNY', 'VIP有效期内解锁全部已发布大厂真题，支持AI追问与单题多维复盘。',
    'PUBLISHED', a.id, UTC_TIMESTAMP(6), JSON_OBJECT('TEXT', 0, 'VOICE', 0, 'VIDEO', 0), 30
FROM admin_users a
WHERE a.role='SUPER_ADMIN' AND a.status='ACTIVE'
    AND NOT EXISTS (SELECT 1 FROM product_skus WHERE code='VIP_MONTHLY')
ORDER BY a.created_at, a.id LIMIT 1;


-- ==================== 5. update_20261118_restrict_english_questions_mysql.sql ====================

-- 本次英文题目下线；保留题目及原审核状态，可按快照恢复。
SET NAMES utf8mb4;
UPDATE question_items SET status='RESTRICTED',updated_at=UTC_TIMESTAMP(6) WHERE status='ACTIVE' AND id IN (
    '013ade5f-797f-47a9-8d80-2128ff560903',
    '0141248b-0730-4e9e-9717-b69a7ba0ecf7',
    '1811d91b-242f-4f8b-8d7d-d771b7f0c382',
    '1a08c467-e4c4-465b-aa67-02f4cae36db2',
    '2e290336-dfc7-4e4c-ba6f-38157249348d',
    '2ff3d516-ac2c-40fe-8fea-91a9d8ff8439',
    '4e7908f0-8655-4b89-957e-0491a7ec5a14',
    '4f924443-17dd-4865-a942-b57545341405',
    '5bbb11a5-f810-46ae-983e-b2e3da84ed5b',
    '6585f10d-efb3-4d7d-8c02-74e5d6eb66f6',
    '6745f611-7f3f-4ca9-b650-3977bf50a7df',
    '6ca53915-12f4-4b4f-84a0-7341ba213751',
    '7054728b-b59d-416a-a4bf-0d48c3c6aa5e',
    '7305fda9-4f75-431f-beb8-39aa9a187f38',
    '869b4e4f-1564-44e4-a092-9de53482972a',
    '8fd98e8e-5eb9-41c7-94ff-49b55bfc5b17',
    '9c3fc0b3-ada8-4be0-8bde-863c5c1a3cb7',
    '9dbe6064-e175-4a75-8672-d76e4bfb6196',
    'a3116d91-ca06-4053-bfb9-556177d5a9ce',
    'a7b7cd15-17ef-4c9e-8e29-2ca7d32d64a8',
    'ad0df755-aea7-42a3-b9ba-89f67aeb47ab',
    'adc84c48-6a87-4ce3-bf86-16a5d4bb1052',
    'b974c139-3c1d-47d2-8bd8-a342d7b454f4',
    'ba95b8f2-043d-4013-b976-21be5b4ea0e2',
    'bffb8e40-782b-4f87-a8ea-5f68ac659c95',
    'c150d182-558a-47b1-8642-b995e2ddd9b5',
    'd42af047-85f1-4a6b-886f-75edc6a5b4d4',
    'd51de841-ff1b-41f8-8ed3-46dacbf3637c',
    'd713486f-e3ca-4b0c-9ff5-968e8ae7adf3',
    'dd0a138f-2393-4b09-95ec-31203afb8139',
    'e9463cef-33fa-46e1-a42d-dcbac8b7247f',
    'ec6c04ae-1e74-4f8e-aa4c-bc797a4bb106',
    'f2ab9ae2-1ce5-4f11-83f5-e187ca8b4428',
    'f38d6cf0-719b-4505-8b37-0d90eaad9b2c',
    'f8c6edde-bcef-4a04-9f4e-1749d9ffaca8',
    'f9d9d619-ffec-4d53-a560-aabe0852fce7',
    'fd69ffed-118c-4e45-a1ed-d1bd71b09ee0',
    '0383c631-ad51-497d-b4e4-6eea13b8c745',
    '051970b1-5927-4f56-ab90-8fe46a74740b',
    '0624e2d2-140c-4105-9cd1-4d556a3471d1',
    '069b584f-4f47-47e7-9989-ac866d4f839e',
    '06a40db1-2bd2-49a0-9b3b-10ee40594b33',
    '06d8bab0-d586-4989-b50f-8218fe4c3717',
    '085bb6df-dbe6-4938-b8da-0fe529be0a8f',
    '0bd32746-ce7b-4744-81e4-5aabf17c1eb9',
    '0c67ffa9-dd3e-4437-a2c9-5130b7c0d42f',
    '0dcea9e9-de52-4f2f-a537-2244069cd089',
    '0efc88f8-c94f-4934-859e-d8ce999b60c6',
    '1064ca0f-a3e4-408a-a12b-eb78bcedc678',
    '1495198d-2797-4b75-af90-0a21b9dd2aa8',
    '16d677eb-efdf-4a5a-8ac2-c5585f0357c9',
    '18e2fa14-97ca-4e3f-a369-5cc9f1b28c5d',
    '1e2fd0cd-81fd-4d87-82ba-c9a4fefe8bef',
    '1e85d426-31ee-47ef-bf5d-e249c736b6f6',
    '1f494dfd-a909-448b-9f73-214db274d8f0',
    '221b13a6-2b28-46b7-8e20-d67be6b5b0fa',
    '28be0514-c2ac-4af2-a1f4-7c05c9c8dc5a',
    '29c4c0e7-a18e-42ed-a180-a80b374738b3',
    '2efc744a-9c28-4306-b508-0344f0413c02',
    '2f87e82b-ecbf-496d-8b36-5dc8bc88a906',
    '30569fcd-eb9b-4001-bf0f-7f19e9c3e1b4',
    '317ea01f-6ffe-4d69-bb80-d065ac79b84f',
    '32b177ee-6397-424f-b9dd-ca921742ccef',
    '3455af02-f66e-4990-adae-4c4fd6f8243d',
    '35764416-f12f-439f-b0aa-1c880073e22a',
    '36f89a24-8f2d-43c8-bd1c-c17a768aaaa1',
    '3a2bfe97-11d3-4f08-b76f-b3f2d7c2c41b',
    '3b3ec22e-b291-4fa8-803b-4aab5f6ddcc9',
    '3e6b473e-613e-4d3b-8a6c-4fb09c3ce5a4',
    '4217fee4-6308-485b-8a6f-33bcf7a3a1ad',
    '42920911-30db-456b-860d-44054e65e53f',
    '42ab0ebe-18e2-4368-82a9-0a4497b23f3d',
    '4aad6436-a7a3-47ed-b330-8cf1c9e70542',
    '4cfb1813-8ed3-4228-9ae9-59962a938fb3',
    '52469195-7228-4d27-aaa9-76714422e1ae',
    '539aef29-9c1f-47c3-a57a-1c2929fc9b25',
    '571bd2f1-e351-4b23-b918-363e22f296f4',
    '575525b7-69e2-4cc0-b5e6-8ef88270cc3f',
    '57e1b721-402e-450a-a82d-8144b169a548',
    '5885de5f-566c-491f-b432-a4a83946afb3',
    '59e34d4f-a6a8-40f7-ae86-7647bf0a8311',
    '5c65a7eb-3a3c-48cd-a098-863c356088f6',
    '5e772f68-bd44-4323-9042-8d5e1cec683b',
    '603846bf-0800-4387-bb21-1c53d87586d0',
    '62467b71-7e79-48a8-a762-673c5c50977f',
    '6325e22f-fbf9-4c9c-a154-174f23c61bd1',
    '681cb3f5-8fab-42e6-81cb-90856b41956e',
    '68ebed22-9d21-4c76-8b72-e01f86dda878',
    '6c4b95e8-5791-45a1-b653-19b764cb1a56',
    '6f156385-d3a1-4fef-a1cd-054ef98e80e8',
    '777bbfe4-e35e-4ccd-8009-ff567990713b',
    '77ba3835-70a6-47b2-8fc3-0270eda149e9',
    '7bce7995-39d4-4305-a70b-8a1bf8774a55',
    '7c58abd1-d626-43f9-9f0d-8a0296a69a10',
    '7c5f1867-6f76-4543-8151-da373b2d470f',
    '7fc7169e-3377-4a87-b590-689d4ea3f551',
    '82a5a1e8-a15f-45ab-9586-6ac390afbc69',
    '83354534-6bea-4505-ad90-6632b4767a08',
    '84070f6e-cc5e-4e34-bf19-98a04cc87e26',
    '87c9f982-72a1-47a6-954f-c443355f4f06',
    '87cdd4e1-a3fa-45eb-ba23-93297abf4354',
    '8cf8754a-434a-4f00-bc46-ea1adedcd093',
    '8d7823ac-9f48-49c5-9461-d57e987e25fc',
    '8e56b742-c79b-4c01-93aa-dad12d4cbc2e',
    '911b236a-8485-4128-ac57-3ae9800b1058',
    '937fcb65-06cb-4f0e-97fc-b42b74c6fb2d',
    '93f8e40b-a807-4842-a299-cc95799b25d6',
    '96ca7d2f-ea22-4fd8-9fa8-97c58f4338c7',
    '99a3c5bf-3a9a-42e7-aa86-b95e95003d8c',
    '9e544075-489b-4cec-80c3-822a2bed2b00',
    '9ea47a05-6ad1-4880-a57e-545ab5e0ff49',
    'a1cbb240-41cb-4387-95db-d288c6b90c3d',
    'a2039684-5cc2-416d-ac96-ae95bd4efec7',
    'a22c40f7-7a61-45ed-bf18-5b26bea73aee',
    'a409f3a9-3290-4bdf-b899-2b5d769cfe74',
    'a417aecf-dc91-4ec5-9ab0-4f889dd619b0',
    'a5280b63-0501-4d67-b4d2-b36a81eeda49',
    'a5416559-3d16-4422-b901-6004be93cc8f',
    'a57c6609-0bba-41f4-a0ee-80f5aec31ac7',
    'a8c8b98d-fadb-4623-b460-6bb1d8e9bb07',
    'ad7b7d5e-8f24-4225-a8ac-434835e9910b',
    'b12d9658-569e-48e5-9fdf-8abc295b9dd8',
    'b1d6445e-60a6-4652-a19b-2d98aff24d0b',
    'b63a92f7-6520-4337-b50c-6edc4d99a137',
    'b8d7f52b-8aab-4f51-9362-d1b82b705f71',
    'bbfba0c3-f03e-44b6-90f0-a43ba72b5e9f',
    'bc77f4fe-4b23-4035-bb79-358dc3be85c2',
    'be2803f4-0bf0-4131-8436-5caf612a41e3',
    'be506552-4a80-4d35-a9b8-d0d377ca604d',
    'bea3d42c-5d56-4b8d-b410-88debeb96f14',
    'c1852942-f151-420e-afed-a45482c93b0b',
    'c32ddd9f-695f-4d85-8fd0-e594771d2390',
    'c493e677-04a0-4cbb-a624-00aa9012cdbc',
    'c56774c3-6f9c-446a-9feb-c63022ab5338',
    'cc4e4d00-a871-414f-935f-e9c8a82785a9',
    'ce05b35f-9256-4892-a426-167a9dab4fdf',
    'd2e22a25-05fd-4dad-ba3b-21aacbf979de',
    'd397fa70-bb51-47e6-9dcf-d032566e58f5',
    'd7d57e92-0288-40a9-8608-b9be7b732c2e',
    'da7e697e-83c1-426e-bbe6-a6edbd5712ce',
    'e06fc886-a4ea-445e-83fd-5987a97fd81e',
    'e2c84d67-a1e3-4986-93d5-79d1399ed6eb',
    'e30a1063-77b5-47db-9140-d83b48297d3e',
    'e54c37c6-3c05-4630-9f05-ec5ca227ca01',
    'e987989a-71f0-4644-8a67-703d6c198e8a',
    'eb75a25e-352b-46d8-b23d-de2f19f676fc',
    'eed0a843-d7c6-411d-ae8c-e482c0dc5502',
    'eee8fce6-70bd-4f5d-a9e9-8d55fec880e5',
    'f2bd8edc-c539-437c-a3f9-8521bb59fc66',
    'fba7abc1-696a-450b-9a20-f8e47a39aeb3',
    'fe56363f-5af0-467b-ada0-573b6b571553',
    '83ce00d3-a477-4b6f-933f-4055fbf2009d',
    'be2a4cc1-c3c4-4e16-bcad-a53872596db6',
    'd4d38b5c-701c-45ca-94b7-01cbb1dcbbad',
    '0111344b-5264-4ca0-8db0-40c7c57813b3',
    '0215a60b-155d-4807-baf2-50ed1994af73',
    '0786bde0-2f08-47d8-9132-98797f0470c9',
    '088145d5-9c29-4a26-a7be-132f0d600781',
    '08f327b8-b87c-4796-96bc-cd3fa6e51aea',
    '0ab98c41-e1b9-4fd1-a80f-d731936c800f',
    '0df41e60-2fbd-47f7-a3a6-adf9b9c82ea8',
    '15273a81-172d-49fb-9414-62e2e9488f52',
    '19129258-9e9d-4b94-ab14-3cd118c14698',
    '1cb45dc9-c2bb-4a45-beca-e548f214c6ca',
    '1f311416-f98e-430e-b804-927acb0af9af',
    '225c00ae-f6f6-4702-b543-c4f2cb8d01fe',
    '232f157e-6649-47e9-b902-ce6d267b186e',
    '240f4e2c-10aa-45a2-8e12-446e961ee75e',
    '2591629a-f59c-432b-bcb8-750f8b523692',
    '2768d406-615a-4d09-b28f-4dee381d530c',
    '297a3ca3-12e9-4c37-bb55-99d85ec8a224',
    '2d9def0f-a514-46a9-a6a9-b9245d1e9972',
    '30bc66e8-ad7a-4aa6-b159-51afaadd3d49',
    '32d0e406-06e6-4413-afae-97391d68232a',
    '3396b2ed-bee7-418d-bb8c-b580ab2b1e48',
    '35528b5f-e8b0-4be6-a296-985a0a963f7d',
    '37e885fc-fe27-42d0-90c6-a859957af38f',
    '408a2dad-335b-4530-a691-a7c3ac983d65',
    '40a300d7-7995-4f27-ab3f-192a52923feb',
    '425f12e0-16e8-4529-8bde-c6e2a38db02e',
    '42e6c0b0-f002-4f08-bc0c-911d618983bd',
    '4532f7d5-4af1-4893-9be8-8b54b5bd3d41',
    '458abd8d-6607-4672-8168-01b3c9219f4d',
    '4871d067-d78f-415e-b87a-2e3bb8f325cb',
    '487789ee-ad72-4d30-abb5-2dc0ebb45bc7',
    '4c822b92-d67e-4ecc-a5a4-a563df354448',
    '4f9a1e4f-0d24-40fb-a69c-23c62cfc42b4',
    '544f30ce-c5aa-4a86-aaad-80f9960cac54',
    '54fa1904-fc45-4450-a839-c91c9c865cee',
    '5735f553-3505-4a3d-b89f-dc37e28e361e',
    '5c2d0c43-c71b-4e89-be5f-69fb8b972856',
    '5cd8e660-125a-49dc-9af0-2cf4c809aa52',
    '5e851499-e840-4282-9c8a-88f69bf74e33',
    '6115dc11-aef7-4761-828e-d7798815fc6b',
    '66fda0cb-79db-4200-9592-06cea433ed43',
    '67250718-21b3-4785-92c1-478db85deb58',
    '67cb150d-92bc-4436-973e-0021133209cc',
    '6baee674-1c63-4402-a07f-e0e937dbcd30',
    '6bda3be2-3fc5-431f-ba55-18c8aed34aae',
    '6c056e56-7022-41eb-b484-64b8f3271af6',
    '6f752e10-a46f-4066-8e56-ed7f4ad35286',
    '708f6217-7ab3-4a2c-8c23-9e17951fab2d',
    '71cf7b00-094b-4b2c-a24c-da7b4dc6f9f6',
    '78e840b1-d550-4deb-a410-7300c65d04ac',
    '7eace5e0-80f9-4887-a9ac-7117df96ab99',
    '7fddb25b-69bb-42c7-a797-5e7401778535',
    '81daaa8c-8cce-4722-a4e1-af5269411680',
    '821191f4-ecde-4a58-b232-8f9e1ee238c1',
    '82658272-9321-4274-8332-b40dd690f11e',
    '846f9709-7905-4dc1-ae47-2dd644e4f21a',
    '852f695b-9349-4cc9-983b-68538a85af16',
    '876775dc-7fa3-4aa6-90b4-ef44d82898a8',
    '898e1768-c648-4023-8679-5c709fddb07e',
    '8ba3d2f6-8919-492c-bb45-2263c6a8fa91',
    '9178f208-1aee-416e-9dd7-da444e8a9f91',
    '923a862b-9f76-49f7-a17b-6ba7eaf00fe9',
    '92b52d96-3713-4cba-bb5b-d15ea724f2c9',
    '943ea305-b9f0-4bda-90d1-7e226b9c1d3c',
    '94e85fd3-68d1-4557-8e56-26ea3d91517d',
    '971d7542-f444-473a-9f87-4189ffef4da0',
    '9a0ba9d2-739b-49cc-9d5c-546e2be52523',
    '9b74d301-8a29-4b23-b9ab-d60ba890d271',
    '9decac7e-f0ed-407f-9b41-acd7db3b80b6',
    'a19b4838-0504-4c91-a0f6-9bfbd2583b7a',
    'a1f8cef0-c0a4-4ef7-bd66-020af9e1cbe4',
    'a6d6d3d7-ea8a-49b6-bbcd-e9145fdda474',
    'a7dc20f4-f92d-43b9-a0fa-8b1bc011aabc',
    'a859159e-95b1-4e5c-9e5f-328768bdb796',
    'abe8273e-2281-4fad-b597-d8976672d781',
    'adaca5f1-655d-4c3a-9125-2d5f4dcb20ca',
    'b3ea7611-4a23-4914-8b12-a55c85d2c703',
    'b7ae74c6-a248-4b55-8d5d-bdfdb8141306',
    'bdae27bf-7265-4926-bad7-04159d412c7a',
    'bfa19f28-42d2-4f1a-bae4-c05a0184407a',
    'c0253916-931c-45a5-ad9f-4611b153fda0',
    'c2ffe16f-924d-4853-87ff-bef9bec615ab',
    'c70a7593-3b8d-43d9-991c-e431431a105d',
    'c89cd540-028d-46a7-ae19-5afeeaeddf6f',
    'c95fa4dd-d7c9-44fb-a6e1-d564f29d1eb6',
    'ca812891-979d-4827-a4c4-b7915c699c5d',
    'cc9e629e-a954-4447-a36a-c19fa2aec468',
    'cfc0553d-c5fa-4f42-a33d-78344330b698',
    'd0fbfec2-7af7-4db3-a240-508a85ec4083',
    'd7897517-ba6f-44c3-959a-29eb0ec38aeb',
    'da1831bd-f2c8-47a6-9878-10e1a8601254',
    'de8e15bb-cf5d-4e63-abcc-f405e5821c96',
    'dfb20545-04b6-4341-8fe4-0d881a0086eb',
    'e18dfcb3-61de-4d7e-b2e4-2f85eca3467e',
    'e3888627-4742-4042-b4ab-d007012a14db',
    'e3a5a9c2-22bb-4e44-b2a7-f77ed37079fb',
    'e3e41b11-263a-4892-9e51-0bd42e342720',
    'e69f2578-1f29-47c1-a271-54a165fa199c',
    'e6a2492d-028c-4ade-8db9-170fd26ce838',
    'e7b28f9a-3f5d-4d4a-9363-5b27ad0e4025',
    'eb1c5f99-3c6f-4fed-a0ba-8b2bab8442a5',
    'ed11dbd0-aee2-44c2-9a98-cf40d77533fc',
    'ee82d47f-7bd7-4cb0-959b-2d5aeb96c60e',
    'eeffc2ad-866b-4a2a-8eb6-451b7c0c3968',
    'f0f4427a-5b33-4f46-a5cd-7d757eea2103',
    'f38394ef-4e06-4b58-bebd-dafbbb013bf3',
    'f3ed8831-4ac9-4cad-88b2-a83264907d98',
    'f4e3c9c1-cee6-4b2b-8681-1e982fa9bf45',
    'f7292bf3-e66d-40e3-9482-4edcd1d7d70f',
    'f9b1195f-35dc-4d02-9955-044480b1882c',
    'fde77c8c-73c2-4c25-b2b2-f120fda74606',
    'ffb0cd26-f492-4b46-bba1-efb8607c7037',
    '1f339b16-563b-49dc-adb8-80d6dd795177',
    'eef80e3f-0cfa-4587-af29-e8c96dd4f713'
);


-- 完成后的结构版本与配置检查
SELECT version_num FROM alembic_version;
SELECT id,enabled,interval_seconds,target_count FROM question_collection_jobs;
SELECT code,version,status,vip_days,amount_minor FROM product_skus WHERE code='VIP_MONTHLY';
