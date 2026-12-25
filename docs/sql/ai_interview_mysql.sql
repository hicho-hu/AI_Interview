-- 天天AI面试服务：MySQL 8.4 全新建库 SQL（含中文表注释和全部字段注释）
-- 当前结构对应 Alembic 版本 t9de852ac43，包含 74 张业务表和 1 张迁移版本表。
-- 仅在空数据库中执行；已有数据库请使用 alembic upgrade head；不要直接执行本建库 SQL。
-- 不包含业务数据或凭证；ID、状态及时间等 ORM 客户端默认值由应用写入。
-- 示例：mysql --default-character-set=utf8mb4 -h 127.0.0.1 -u root AI_Interview < docs/sql/ai_interview_mysql.sql
-- 本文件由 scripts/export_schema_sql.py 生成；MySQL DDL 会隐式提交。

SET NAMES utf8mb4;

CREATE TABLE alembic_version (
    version_num VARCHAR(32) NOT NULL COMMENT '当前已应用的 Alembic 迁移版本号，由迁移工具维护，不是业务版本',
    CONSTRAINT alembic_version_pkc PRIMARY KEY (version_num)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='Alembic 数据库迁移版本标记，由迁移工具维护' COLLATE utf8mb4_0900_ai_ci;

CREATE TABLE admin_users (
    id VARCHAR(36) NOT NULL COMMENT '记录唯一标识（UUID）',
    created_at DATETIME(6) NOT NULL COMMENT '创建时间（UTC）',
    updated_at DATETIME(6) NOT NULL COMMENT '更新时间（UTC）',
    login_name VARCHAR(80) NOT NULL COMMENT '管理员登录名',
    display_name VARCHAR(80) NOT NULL COMMENT '管理员显示姓名',
    password_hash VARCHAR(256) NOT NULL COMMENT 'scrypt 密码散列，包含随机盐；不保存明文',
    `role` VARCHAR(24) NOT NULL COMMENT '角色：SUPER_ADMIN/OPERATIONS/SUPPORT/QUALITY/FINANCE/AUDITOR',
    status VARCHAR(24) NOT NULL COMMENT '状态：ACTIVE=启用，DISABLED=禁用',
    mfa_secret_encrypted LONGTEXT COMMENT '加密的 TOTP 密钥；空表示未启用 MFA',
    last_mfa_step BIGINT COMMENT '最近使用的 TOTP 时间步，防止重放',
    last_login_at DATETIME(6) COMMENT '最近登录时间（UTC）',
    PRIMARY KEY (id),
    UNIQUE (login_name)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='独立后台管理员账号、角色及多因素认证，不复用求职者身份' COLLATE utf8mb4_0900_bin;

CREATE INDEX ix_admin_users_created_at ON admin_users (created_at);

CREATE TABLE interview_companies (
    id VARCHAR(36) NOT NULL COMMENT '公司信息主键 ID',
    code VARCHAR(40) NOT NULL COMMENT '稳定公司编码，例如 ALIBABA/TENCENT/BYTEDANCE',
    name VARCHAR(100) NOT NULL COMMENT '公司展示名称，例如阿里巴巴、腾讯',
    full_name VARCHAR(200) NOT NULL COMMENT '公司或集团全称；用于题库展示，不表示法定主体认定',
    aliases_json JSON NOT NULL COMMENT '公司及品牌检索别名 JSON；品牌关系仅供检索',
    website_url VARCHAR(1000) NOT NULL COMMENT '公司官网 HTTPS 地址',
    logo_url VARCHAR(1000) COMMENT '公司标志图片 HTTPS 地址；未配置时为空',
    industry VARCHAR(100) NOT NULL COMMENT '公司业务领域展示分类',
    description TEXT NOT NULL COMMENT '公司简介，供前端公司题库页面展示',
    status VARCHAR(16) NOT NULL COMMENT '展示状态：ACTIVE=可展示，HIDDEN=隐藏',
    sort_order INTEGER NOT NULL COMMENT '前端展示排序值，数值越小越靠前',
    created_at DATETIME(6) NOT NULL COMMENT '创建时间 UTC，精度微秒',
    updated_at DATETIME(6) NOT NULL COMMENT '更新时间 UTC，精度微秒',
    PRIMARY KEY (id),
    UNIQUE (code),
    UNIQUE (name)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='公司基础信息与品牌别名；供公司题库和前端展示' COLLATE utf8mb4_0900_bin;

CREATE TABLE interview_positions (
    id VARCHAR(36) NOT NULL COMMENT '岗位分类主键 ID',
    code VARCHAR(40) NOT NULL COMMENT '稳定岗位编码，例如 JAVA_BACKEND/FRONTEND/AI_APPLICATION；GENERAL为通用沟通题',
    name VARCHAR(100) NOT NULL COMMENT '招聘岗位展示名称',
    family VARCHAR(32) NOT NULL COMMENT '岗位族：BACKEND/FRONTEND/TEST/AI/SRE/CPP/GENERAL',
    description VARCHAR(500) NOT NULL COMMENT '岗位分类说明与题目适用范围',
    status VARCHAR(16) NOT NULL COMMENT '岗位状态：ACTIVE=启用，HIDDEN=停用',
    sort_order INTEGER NOT NULL COMMENT '前端排序值，数值越小越靠前',
    created_at DATETIME(6) NOT NULL COMMENT '创建时间 UTC，精度微秒',
    updated_at DATETIME(6) NOT NULL COMMENT '更新时间 UTC，精度微秒',
    PRIMARY KEY (id),
    UNIQUE (code)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='招聘岗位分类；模拟面试按岗位关联先过滤技术题' COLLATE utf8mb4_0900_bin;

CREATE TABLE payment_channel_configs (
    id VARCHAR(36) NOT NULL COMMENT '记录唯一标识（UUID）',
    created_at DATETIME(6) NOT NULL COMMENT '创建时间（UTC）',
    updated_at DATETIME(6) NOT NULL COMMENT '更新时间（UTC）',
    channel VARCHAR(16) NOT NULL COMMENT '渠道：WECHAT/ALIPAY',
    environment VARCHAR(16) NOT NULL COMMENT '环境：sandbox/production',
    config_encrypted LONGTEXT NOT NULL COMMENT '加密商户标识、HTTPS 回调与密钥引用；无明文私钥',
    enabled BOOL NOT NULL COMMENT '配置开关，不代表真实支付已接通',
    version INTEGER NOT NULL COMMENT '配置版本号',
    PRIMARY KEY (id),
    CONSTRAINT uq_payment_channel_environment UNIQUE (channel, environment)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='支付渠道配置元数据；微信Native及JSAPI配置加密保存，真实密钥仅保存在服务器环境或Secret文件' COLLATE utf8mb4_0900_bin;

CREATE INDEX ix_payment_channel_configs_created_at ON payment_channel_configs (created_at);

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

CREATE TABLE question_sources (
    id VARCHAR(36) NOT NULL COMMENT '来源配置主键 ID',
    name VARCHAR(200) NOT NULL COMMENT '数据源名称',
    author_name VARCHAR(200) NOT NULL COMMENT '来源作者或组织名称；未知时填写来源机构',
    source_type VARCHAR(16) NOT NULL COMMENT '来源类型：GITHUB=GitHub仓库，RSS=授权订阅，WEB=公开页面元数据目录',
    source_url VARCHAR(1000) NOT NULL COMMENT '仓库或 RSS 地址',
    source_url_hash VARCHAR(64) NOT NULL COMMENT '规范化来源 URL 的 SHA-256，用于唯一约束',
    owner VARCHAR(100) COMMENT 'GitHub 仓库所有者',
    repo VARCHAR(150) COMMENT 'GitHub 仓库名称',
    branch VARCHAR(150) COMMENT 'GitHub 同步分支',
    include_json JSON NOT NULL COMMENT '允许采集的目录和文件类型 JSON',
    permission_status VARCHAR(24) NOT NULL COMMENT '许可状态：AUTHORIZED/OPEN_LICENSE/METADATA_ONLY/PENDING/RESTRICTED',
    license_type VARCHAR(100) NOT NULL COMMENT '许可证标识；未知时 UNKNOWN',
    commercial_allowed BOOL NOT NULL COMMENT '是否允许商业用途',
    attribution_required BOOL NOT NULL COMMENT '是否要求署名',
    enabled BOOL NOT NULL COMMENT '是否启用定时采集',
    cursor_json JSON NOT NULL COMMENT '增量游标：ETag、RSS GUID、文件 SHA 等',
    last_crawl_at DATETIME COMMENT '最近采集时间 UTC',
    last_crawl_status VARCHAR(24) COMMENT '最近任务状态',
    last_error VARCHAR(500) COMMENT '最近错误摘要',
    created_at DATETIME NOT NULL COMMENT '创建时间 UTC',
    updated_at DATETIME NOT NULL COMMENT '更新时间 UTC',
    PRIMARY KEY (id),
    UNIQUE (source_url_hash)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='经许可登记的面试题采集来源与增量游标' COLLATE utf8mb4_0900_bin;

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

CREATE TABLE revoked_tokens (
    jti VARCHAR(36) NOT NULL COMMENT '被撤销 JWT 的唯一标识，用于拦截该令牌',
    expires_at DATETIME(6) NOT NULL COMMENT '原登录令牌的到期时间（UTC），到期后可清理撤销记录',
    id VARCHAR(36) NOT NULL COMMENT '记录唯一标识（UUID，由应用生成）',
    created_at DATETIME(6) NOT NULL COMMENT '记录创建时间（UTC，精确到微秒，由应用写入）',
    updated_at DATETIME(6) NOT NULL COMMENT '记录最近更新时间（UTC，由应用在修改记录时刷新）',
    PRIMARY KEY (id),
    UNIQUE (jti)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='已撤销的登录令牌，用于退出后禁止旧令牌继续访问' COLLATE utf8mb4_0900_bin;

CREATE INDEX ix_revoked_tokens_expires_at ON revoked_tokens (expires_at);

CREATE TABLE user_uid_sequences (
    name VARCHAR(32) NOT NULL COMMENT '编号序列名称；users=公开用户UID序列',
    next_uid BIGINT NOT NULL COMMENT '下一次分配的公开用户UID，初始10000000；与用户创建在同一事务中递增',
    PRIMARY KEY (name)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='公开用户UID分配序列；数据库行锁保证多进程并发注册不重复，不依赖Redis' COLLATE utf8mb4_0900_bin;

CREATE TABLE users (
    openid_hash VARCHAR(64) NOT NULL COMMENT '登录身份的 HMAC-SHA256 哈希，不保存明文微信 OpenID',
    nickname VARCHAR(80) NOT NULL COMMENT '用户显示昵称',
    status VARCHAR(24) NOT NULL COMMENT '账号状态：ACTIVE=正常，FROZEN=冻结，DELETING=删除中，DELETED=已删除',
    credits INTEGER NOT NULL COMMENT '当前可用面试次数；创建面试时扣减预占，未消费释放时归还',
    id BIGINT NOT NULL COMMENT '用户数字主键：从10000000开始递增，与users.uid一致；关联业务表的用户归属',
    created_at DATETIME(6) NOT NULL COMMENT '记录创建时间（UTC，精确到微秒，由应用写入）',
    updated_at DATETIME(6) NOT NULL COMMENT '记录最近更新时间（UTC，由应用在修改记录时刷新）',
    uid BIGINT NOT NULL COMMENT '用户数字编号：与users.id相同，从10000000开始递增，唯一且不复用',
    PRIMARY KEY (id),
    UNIQUE (openid_hash),
    CONSTRAINT ck_users_id_matches_uid CHECK (id = uid)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='用户账号、昵称、账号状态及剩余面试额度' COLLATE utf8mb4_0900_bin;

CREATE UNIQUE INDEX ux_users_uid ON users (uid);

CREATE TABLE admin_approval_requests (
    id VARCHAR(36) NOT NULL COMMENT '记录唯一标识（UUID）',
    created_at DATETIME(6) NOT NULL COMMENT '创建时间（UTC）',
    updated_at DATETIME(6) NOT NULL COMMENT '更新时间（UTC）',
    applicant_id VARCHAR(36) NOT NULL COMMENT '申请管理员 ID',
    reviewer_id VARCHAR(36) COMMENT '审核管理员 ID；不得等于申请人',
    kind VARCHAR(40) NOT NULL COMMENT '类型：PRODUCT_PUBLISH/PAYMENT_CONFIG/ENTITLEMENT_GRANT/REFUND',
    resource_id VARCHAR(120) NOT NULL COMMENT '目标资源 ID',
    payload_encrypted LONGTEXT NOT NULL COMMENT '加密申请内容快照',
    reason VARCHAR(500) NOT NULL COMMENT '申请理由及关联工单',
    status VARCHAR(24) NOT NULL COMMENT '状态：PENDING/APPROVED/REJECTED',
    review_note VARCHAR(500) COMMENT '审核意见',
    PRIMARY KEY (id),
    FOREIGN KEY(applicant_id) REFERENCES admin_users (id),
    FOREIGN KEY(reviewer_id) REFERENCES admin_users (id)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='关键操作双人审批，保存不可变更快照' COLLATE utf8mb4_0900_bin;

CREATE INDEX ix_admin_approval_requests_created_at ON admin_approval_requests (created_at);

CREATE TABLE admin_audit_logs (
    id VARCHAR(36) NOT NULL COMMENT '记录唯一标识（UUID）',
    created_at DATETIME(6) NOT NULL COMMENT '创建时间（UTC）',
    updated_at DATETIME(6) NOT NULL COMMENT '更新时间（UTC）',
    admin_id VARCHAR(36) COMMENT '操作管理员 ID；登录失败时可空',
    action VARCHAR(80) NOT NULL COMMENT '操作类型',
    resource_id VARCHAR(120) NOT NULL COMMENT '资源 ID，不记录媒体 URL 和业务正文',
    reason VARCHAR(500) NOT NULL COMMENT '业务操作原因；不应填入敏感数据',
    result VARCHAR(24) NOT NULL COMMENT '结果：SUCCESS/DENIED',
    ip VARCHAR(64) NOT NULL COMMENT '请求来源 IP',
    request_id VARCHAR(80) NOT NULL COMMENT '请求追踪 ID',
    PRIMARY KEY (id),
    FOREIGN KEY(admin_id) REFERENCES admin_users (id)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='后台追加式操作审计，业务 API 不提供更新或删除' COLLATE utf8mb4_0900_bin;

CREATE INDEX ix_admin_audit_logs_created_at ON admin_audit_logs (created_at);

CREATE TABLE admin_idempotency_records (
    id VARCHAR(36) NOT NULL COMMENT '记录唯一标识（UUID）',
    created_at DATETIME(6) NOT NULL COMMENT '创建时间（UTC）',
    updated_at DATETIME(6) NOT NULL COMMENT '更新时间（UTC）',
    admin_id VARCHAR(36) NOT NULL COMMENT '管理员 ID，关联 admin_users.id',
    scope VARCHAR(120) NOT NULL COMMENT '操作作用域',
    `key` VARCHAR(120) NOT NULL COMMENT '客户端幂等键',
    request_hash VARCHAR(64) NOT NULL COMMENT '请求内容 SHA256 摘要',
    response_encrypted LONGTEXT NOT NULL COMMENT '加密响应快照；不保存播放 URL',
    PRIMARY KEY (id),
    CONSTRAINT uq_admin_idempotency UNIQUE (admin_id, scope, `key`),
    FOREIGN KEY(admin_id) REFERENCES admin_users (id)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='管理员写操作幂等请求与加密响应' COLLATE utf8mb4_0900_bin;

CREATE INDEX ix_admin_idempotency_records_created_at ON admin_idempotency_records (created_at);

CREATE TABLE admin_sessions (
    id VARCHAR(36) NOT NULL COMMENT '记录唯一标识（UUID）',
    created_at DATETIME(6) NOT NULL COMMENT '创建时间（UTC）',
    updated_at DATETIME(6) NOT NULL COMMENT '更新时间（UTC）',
    admin_id VARCHAR(36) NOT NULL COMMENT '管理员 ID，关联 admin_users.id',
    token_id VARCHAR(36) NOT NULL COMMENT 'JWT jti 唯一标识',
    expires_at DATETIME(6) NOT NULL COMMENT '会话到期时间（UTC）',
    revoked_at DATETIME(6) COMMENT '撤销时间（UTC）',
    PRIMARY KEY (id),
    FOREIGN KEY(admin_id) REFERENCES admin_users (id),
    UNIQUE (token_id)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='后台可撤销会话；JWT audience 与求职端隔离' COLLATE utf8mb4_0900_bin;

CREATE INDEX ix_admin_sessions_created_at ON admin_sessions (created_at);

CREATE TABLE audit_logs (
    user_id BIGINT NOT NULL COMMENT '所属用户 ID，关联 users.id，用于数据归属校验；BIGINT数字编号，关联users.id',
    action VARCHAR(60) NOT NULL COMMENT '操作标识，例如授权、创建面试、提交回答、删除数据等审计事件',
    resource_id VARCHAR(120) NOT NULL COMMENT '操作涉及的资源标识；通常为业务记录 ID，也可为授权类型',
    request_id VARCHAR(80) COMMENT '本次操作的 HTTP 请求追踪 ID',
    id VARCHAR(36) NOT NULL COMMENT '记录唯一标识（UUID，由应用生成）',
    created_at DATETIME(6) NOT NULL COMMENT '记录创建时间（UTC，精确到微秒，由应用写入）',
    updated_at DATETIME(6) NOT NULL COMMENT '记录最近更新时间（UTC，由应用在修改记录时刷新）',
    PRIMARY KEY (id),
    FOREIGN KEY(user_id) REFERENCES users (id)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='用户或管理员关键操作的审计记录，不保存敏感业务原文' COLLATE utf8mb4_0900_bin;

CREATE INDEX ix_audit_logs_user_id ON audit_logs (user_id);

CREATE TABLE email_challenges (
    id VARCHAR(36) NOT NULL COMMENT '记录唯一标识（UUID）',
    created_at DATETIME(6) NOT NULL COMMENT '创建时间（UTC）',
    updated_at DATETIME(6) NOT NULL COMMENT '最后变更时间（UTC）',
    user_id BIGINT COMMENT '绑定邮箱的操作用户 ID；注册或找回密码时为空；BIGINT数字编号，关联users.id',
    email_hash VARCHAR(64) NOT NULL COMMENT '验证码目标邮箱 HMAC',
    purpose VARCHAR(24) NOT NULL COMMENT '用途：REGISTER/RESET_PASSWORD/BIND_EMAIL',
    code_hash VARCHAR(64) NOT NULL COMMENT '验证码 HMAC，不保存或记录明文验证码',
    expires_at DATETIME(6) NOT NULL COMMENT '验证码过期时间（UTC）',
    used_at DATETIME(6) COMMENT '成功消费时间（UTC）；空表示未使用',
    PRIMARY KEY (id),
    FOREIGN KEY(user_id) REFERENCES users (id)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='邮箱验证码挑战，限定用途、收件人、有效期和一次性消费' COLLATE utf8mb4_0900_bin;

CREATE TABLE idempotency_records (
    user_id BIGINT NOT NULL COMMENT '所属用户 ID，关联 users.id，用于数据归属校验；BIGINT数字编号，关联users.id',
    scope VARCHAR(200) NOT NULL COMMENT '幂等操作范围，区分创建面试、提交回答、结束、订单等操作',
    `key` VARCHAR(120) NOT NULL COMMENT '客户端 Idempotency-Key；与 user_id、scope 组合唯一，区分大小写',
    request_hash VARCHAR(64) NOT NULL COMMENT '规范化请求内容的 SHA-256 摘要，识别同键不同请求',
    response_encrypted LONGTEXT NOT NULL COMMENT '加密原始响应 JSON；重复请求直接返回该结果',
    id VARCHAR(36) NOT NULL COMMENT '记录唯一标识（UUID，由应用生成）',
    created_at DATETIME(6) NOT NULL COMMENT '记录创建时间（UTC，精确到微秒，由应用写入）',
    updated_at DATETIME(6) NOT NULL COMMENT '记录最近更新时间（UTC，由应用在修改记录时刷新）',
    PRIMARY KEY (id),
    UNIQUE (user_id, scope, `key`),
    FOREIGN KEY(user_id) REFERENCES users (id)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='关键写操作的幂等键、请求摘要及原始响应快照' COLLATE utf8mb4_0900_bin;

CREATE TABLE interview_credit_balances (
    id VARCHAR(36) NOT NULL COMMENT '分类权益余额记录 ID（UUID）',
    user_id BIGINT NOT NULL COMMENT '权益所属用户 ID，关联 users.id；BIGINT数字编号，关联users.id',
    mode VARCHAR(16) NOT NULL COMMENT '面试类型：TEXT=文字、VOICE=语音、VIDEO=视频',
    remaining INTEGER NOT NULL COMMENT '该类型可用次数，单位次；不含已预占次数和历史通用次数' DEFAULT '0',
    created_at DATETIME(6) NOT NULL COMMENT '创建时间（UTC）',
    updated_at DATETIME(6) NOT NULL COMMENT '最后变更时间（UTC）',
    PRIMARY KEY (id),
    CONSTRAINT uq_credit_balance_user_mode UNIQUE (user_id, mode),
    CONSTRAINT ck_credit_balance_nonnegative CHECK (remaining >= 0),
    FOREIGN KEY(user_id) REFERENCES users (id)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='按文字、语音、视频分别管理可用面试次数；旧通用次数继续存储于 users.credits' COLLATE utf8mb4_0900_bin;

CREATE TABLE invitation_codes (
    id VARCHAR(36) NOT NULL COMMENT '记录唯一标识（UUID）',
    created_at DATETIME(6) NOT NULL COMMENT '创建时间（UTC）',
    updated_at DATETIME(6) NOT NULL COMMENT '最后变更时间（UTC）',
    user_id BIGINT NOT NULL COMMENT '邀请人用户 ID；BIGINT数字编号，关联users.id',
    code VARCHAR(24) NOT NULL COMMENT '公开邀请码，大小写规范化',
    PRIMARY KEY (id),
    UNIQUE (user_id),
    FOREIGN KEY(user_id) REFERENCES users (id),
    UNIQUE (code)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='每个用户唯一的邀请码；注册归因后不可重绑邀请人' COLLATE utf8mb4_0900_bin;

CREATE TABLE invitation_configs (
    id VARCHAR(36) NOT NULL COMMENT '记录唯一标识（UUID）',
    created_at DATETIME(6) NOT NULL COMMENT '创建时间（UTC）',
    updated_at DATETIME(6) NOT NULL COMMENT '最后变更时间（UTC）',
    version INTEGER NOT NULL COMMENT '配置版本号，递增且唯一',
    enabled BOOL NOT NULL COMMENT '是否启用邀请奖励',
    threshold INTEGER NOT NULL COMMENT '邀请人每累计多少名有效新注册用户获得一次奖励，单位人',
    inviter_rewards JSON NOT NULL COMMENT '邀请人每达门槛发放的 TEXT/VOICE/VIDEO 次数组合',
    invitee_rewards JSON NOT NULL COMMENT '受邀人成功注册额外发放的 TEXT/VOICE/VIDEO 次数组合',
    created_by VARCHAR(36) NOT NULL COMMENT '发布配置的管理员 ID',
    PRIMARY KEY (id),
    UNIQUE (version),
    FOREIGN KEY(created_by) REFERENCES admin_users (id)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='邀请活动配置版本；新版本仅影响之后验证邮箱并注册的用户' COLLATE utf8mb4_0900_bin;

CREATE TABLE job_profiles (
    user_id BIGINT NOT NULL COMMENT '所属用户 ID，关联 users.id，用于数据归属校验；BIGINT数字编号，关联users.id',
    job_title VARCHAR(120) NOT NULL COMMENT '目标招聘岗位名称，例如 Python 后端工程师',
    seniority VARCHAR(30) NOT NULL COMMENT '岗位级别：JUNIOR=初级，MIDDLE=中级，SENIOR=高级，EXPERT=专家',
    jd_encrypted LONGTEXT NOT NULL COMMENT '加密保存的招聘岗位描述 JD 原文',
    profile_encrypted LONGTEXT COMMENT '加密岗位画像 JSON，包含职责、技能、经验要求及能力维度',
    status VARCHAR(24) NOT NULL COMMENT '岗位解析状态：PREPARING=处理中，READY=就绪，FAILED=失败，DELETED=已删除',
    task_id VARCHAR(36) COMMENT '岗位解析异步任务 ID，对应 outbox_events.id；任务创建前可为空',
    id VARCHAR(36) NOT NULL COMMENT '记录唯一标识（UUID，由应用生成）',
    created_at DATETIME(6) NOT NULL COMMENT '记录创建时间（UTC，精确到微秒，由应用写入）',
    updated_at DATETIME(6) NOT NULL COMMENT '记录最近更新时间（UTC，由应用在修改记录时刷新）',
    PRIMARY KEY (id),
    FOREIGN KEY(user_id) REFERENCES users (id)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='目标岗位 JD、岗位级别及 AI 解析出的结构化岗位画像' COLLATE utf8mb4_0900_bin;

CREATE INDEX ix_job_profiles_user_id ON job_profiles (user_id);

CREATE TABLE orders (
    user_id BIGINT NOT NULL COMMENT '所属用户 ID，关联 users.id，用于数据归属校验；BIGINT数字编号，关联users.id',
    product_code VARCHAR(40) NOT NULL COMMENT '产品编码：SINGLE=单次，PACK_10=10 次套餐，MONTHLY=20 次月度额度包',
    amount_minor INTEGER NOT NULL COMMENT '订单应付金额，单位人民币分',
    credits INTEGER NOT NULL COMMENT '订单支付成功后发放的面试次数',
    currency VARCHAR(3) NOT NULL COMMENT '订单币种代码，当前为 CNY（人民币）',
    status VARCHAR(24) NOT NULL COMMENT '订单状态：PENDING=待支付，PAID=已支付，REFUNDED=已全额退款',
    provider_trade_no VARCHAR(120) COMMENT '支付供应商唯一交易流水号；未支付时为空，开发支付使用 dev 前缀',
    paid_at DATETIME(6) COMMENT '支付成功时间（UTC）；未支付时为空',
    refunded_at DATETIME(6) COMMENT '全额退款完成时间（UTC）；未退款时为空',
    id VARCHAR(36) NOT NULL COMMENT '记录唯一标识（UUID，由应用生成）',
    created_at DATETIME(6) NOT NULL COMMENT '记录创建时间（UTC，精确到微秒，由应用写入）',
    updated_at DATETIME(6) NOT NULL COMMENT '记录最近更新时间（UTC，由应用在修改记录时刷新）',
    PRIMARY KEY (id),
    FOREIGN KEY(user_id) REFERENCES users (id),
    UNIQUE (provider_trade_no)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='训练额度套餐订单、支付状态及退款信息' COLLATE utf8mb4_0900_bin;

CREATE INDEX ix_orders_user_id ON orders (user_id);

CREATE TABLE outbox_events (
    user_id BIGINT NOT NULL COMMENT '所属用户 ID，关联 users.id，用于数据归属校验；BIGINT数字编号，关联users.id',
    event_type VARCHAR(40) NOT NULL COMMENT '任务类型，例如 PARSE_JOB、PARSE_RESUME、PREPARE_INTERVIEW、PROCESS_ANSWER、GENERATE_REPORT、DELETE_MEDIA、DELETE_USER',
    aggregate_id VARCHAR(36) NOT NULL COMMENT '本任务操作的业务对象 ID，具体含义由 event_type 决定',
    payload_encrypted LONGTEXT COMMENT '加密任务输入 JSON，例如回答分段资产列表或报告冻结快照',
    result_encrypted LONGTEXT COMMENT '加密任务结果 JSON；任务成功前可为空',
    status VARCHAR(24) NOT NULL COMMENT '任务状态：PENDING=待处理，QUEUED=已入队，RUNNING=执行中，RETRYING=等待重试，SUCCEEDED=成功，FAILED=失败，CANCELLED=取消',
    retry_count INTEGER NOT NULL COMMENT '当前处理周期内已失败次数，用于退避和判断重试上限',
    available_at DATETIME(6) NOT NULL COMMENT '任务最早可执行时间（UTC），延迟重试时向后推迟',
    lease_until DATETIME(6) COMMENT '派发或执行租约到期时间（UTC），过期后可重新领取',
    lease_token VARCHAR(36) COMMENT '执行租约唯一令牌，用于防止并发重复领取和过期执行者写回',
    error_code VARCHAR(80) COMMENT '最近一次任务失败的业务错误码',
    request_id VARCHAR(80) COMMENT '创建任务的 HTTP 请求追踪 ID；定时任务可为空',
    id VARCHAR(36) NOT NULL COMMENT '记录唯一标识（UUID，由应用生成）',
    created_at DATETIME(6) NOT NULL COMMENT '记录创建时间（UTC，精确到微秒，由应用写入）',
    updated_at DATETIME(6) NOT NULL COMMENT '记录最近更新时间（UTC，由应用在修改记录时刷新）',
    PRIMARY KEY (id),
    FOREIGN KEY(user_id) REFERENCES users (id)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='事务 Outbox 与异步任务，支持可靠派发、租约和失败重试' COLLATE utf8mb4_0900_bin;

CREATE INDEX ix_outbox_dispatch ON outbox_events (status, available_at);

CREATE INDEX ix_outbox_events_user_id ON outbox_events (user_id);

CREATE TABLE product_skus (
    id VARCHAR(36) NOT NULL COMMENT '记录唯一标识（UUID）',
    created_at DATETIME(6) NOT NULL COMMENT '创建时间（UTC）',
    updated_at DATETIME(6) NOT NULL COMMENT '更新时间（UTC）',
    code VARCHAR(40) NOT NULL COMMENT '商品 SKU 编码',
    version INTEGER NOT NULL COMMENT '配置版本号，从 1 递增',
    name VARCHAR(100) NOT NULL COMMENT '商品显示名',
    kind VARCHAR(24) NOT NULL COMMENT '类型：SINGLE/MONTH/QUARTER/YEAR/PACK',
    amount_minor INTEGER NOT NULL COMMENT '售价（人民币分）',
    original_minor INTEGER NOT NULL COMMENT '原价（人民币分）',
    credits INTEGER NOT NULL COMMENT '一次性发放的面试次数，不按月重置',
    validity_days INTEGER NOT NULL COMMENT '计划有效天数，首版仅配置，不执行到期回收',
    currency VARCHAR(3) NOT NULL COMMENT '币种：CNY',
    description VARCHAR(500) NOT NULL COMMENT '商品描述',
    status VARCHAR(24) NOT NULL COMMENT '状态：DRAFT/IN_REVIEW/PUBLISHED/RETIRED',
    created_by VARCHAR(36) NOT NULL COMMENT '创建管理员 ID',
    published_at DATETIME(6) COMMENT '发布时间（UTC）',
    interview_credits JSON COMMENT '按面试类型发放的次数：TEXT=文字、VOICE=语音、VIDEO=视频；NULL=历史通用次数套餐',
    vip_days INTEGER NOT NULL COMMENT '购买商品后发放的VIP有效天数，单位天；0=不含VIP，按订单快照发放' DEFAULT '0',
    new_user_only BOOL NOT NULL COMMENT '是否仅限新用户首单：须在注册时限内且从未成功支付；退款不恢复资格' DEFAULT false,
    new_user_window_days INTEGER NOT NULL COMMENT '新用户首单可购注册时限，单位24小时天数，1至365天；仅new_user_only为真时生效' DEFAULT '7',
    PRIMARY KEY (id),
    CONSTRAINT uq_product_sku_version UNIQUE (code, version),
    FOREIGN KEY(created_by) REFERENCES admin_users (id)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='按 SKU 和版本保存商品配置，已发布版本只影响新订单' COLLATE utf8mb4_0900_bin;

CREATE INDEX ix_product_skus_created_at ON product_skus (created_at);

CREATE TABLE promotion_links (
    id VARCHAR(36) NOT NULL COMMENT '记录唯一标识（UUID）',
    created_at DATETIME(6) NOT NULL COMMENT '创建时间（UTC）',
    updated_at DATETIME(6) NOT NULL COMMENT '最后变更时间（UTC）',
    code VARCHAR(24) NOT NULL COMMENT '公开推广码，唯一',
    name VARCHAR(100) NOT NULL COMMENT '推广活动名称',
    promoter_name VARCHAR(100) NOT NULL COMMENT '推广合作方或推广人名称',
    rate_bps INTEGER NOT NULL COMMENT '佣金比例，单位基点；100表示百分之一，范围0至10000',
    status VARCHAR(16) NOT NULL COMMENT '链接状态：ACTIVE=可用于新注册，DISABLED=停止新注册归因',
    created_by VARCHAR(36) NOT NULL COMMENT '创建推广链接的管理员 ID',
    alipay_account_encrypted LONGTEXT COMMENT '线下打款用支付宝账号（加密存储）',
    PRIMARY KEY (id),
    UNIQUE (code),
    FOREIGN KEY(created_by) REFERENCES admin_users (id)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='管理后台创建的分佣推广链接及佣金配置' COLLATE utf8mb4_0900_bin;

CREATE TABLE question_crawl_runs (
    id VARCHAR(36) NOT NULL COMMENT '采集运行记录主键 ID',
    source_id VARCHAR(36) NOT NULL COMMENT '来源配置 ID',
    trigger_type VARCHAR(16) NOT NULL COMMENT '触发方式：SCHEDULED/MANUAL',
    status VARCHAR(16) NOT NULL COMMENT '状态：RUNNING/SUCCEEDED/PARTIAL/FAILED',
    scanned_count INTEGER NOT NULL COMMENT '扫描数，单位条',
    created_count INTEGER NOT NULL COMMENT '新增题数，单位道',
    duplicate_count INTEGER NOT NULL COMMENT '重复题数，单位道',
    failed_count INTEGER NOT NULL COMMENT '失败数，单位条',
    error_summary VARCHAR(1000) COMMENT '失败原因摘要',
    started_at DATETIME NOT NULL COMMENT '开始时间 UTC',
    finished_at DATETIME COMMENT '结束时间 UTC',
    PRIMARY KEY (id),
    FOREIGN KEY(source_id) REFERENCES question_sources (id)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='定时或人工触发的题库采集运行记录与计数' COLLATE utf8mb4_0900_bin;

CREATE TABLE question_items (
    id VARCHAR(36) NOT NULL COMMENT '题目主键 ID',
    question_text TEXT NOT NULL COMMENT '清洗后的题目正文',
    question_type VARCHAR(80) NOT NULL COMMENT '题型分类',
    job_families_json JSON NOT NULL COMMENT '岗位族标签 JSON',
    skills_json JSON NOT NULL COMMENT '技能标签 JSON',
    company_labels_json JSON NOT NULL COMMENT '公开面经关联公司标签 JSON；不代表企业官方确认',
    position_codes_json JSON NOT NULL COMMENT '适用岗位编码 JSON',
    knowledge_points_json JSON NOT NULL COMMENT '考察知识点 JSON',
    experience_min_years INTEGER COMMENT '适用最低工作年限，单位年',
    experience_max_years INTEGER COMMENT '适用最高工作年限，单位年',
    assessment_objective VARCHAR(500) NOT NULL COMMENT '考察目标',
    reference_answer TEXT COMMENT '经审核的参考答案；未经审核时为空',
    scoring_criteria_json JSON NOT NULL COMMENT '经审核的评分标准 JSON',
    frequency_score INTEGER NOT NULL COMMENT '考察频率估计分值，0 至 100',
    language VARCHAR(12) NOT NULL COMMENT '题目语言',
    difficulty VARCHAR(16) NOT NULL COMMENT '难度：EASY/MEDIUM/HARD/UNKNOWN',
    normalized_hash VARCHAR(64) NOT NULL COMMENT '规范化正文 SHA-256',
    source_id VARCHAR(36) NOT NULL COMMENT '来源配置 ID',
    source_url VARCHAR(1500) NOT NULL COMMENT '原始文件或条目链接',
    source_path VARCHAR(1000) NOT NULL COMMENT '仓库路径或 RSS GUID',
    source_revision VARCHAR(100) COMMENT 'Git commit SHA 或更新时间',
    attribution VARCHAR(300) NOT NULL COMMENT '来源署名',
    license_type VARCHAR(100) NOT NULL COMMENT '入库时许可证快照',
    commercial_allowed BOOL NOT NULL COMMENT '入库时商业许可快照',
    attribution_required BOOL NOT NULL COMMENT '入库时署名要求快照',
    status VARCHAR(16) NOT NULL COMMENT '题目状态：ACTIVE/RESTRICTED/REJECTED',
    review_status VARCHAR(16) NOT NULL COMMENT '内容审核状态：PENDING/APPROVED/REJECTED',
    created_at DATETIME NOT NULL COMMENT '创建时间 UTC',
    updated_at DATETIME NOT NULL COMMENT '更新时间 UTC',
    PRIMARY KEY (id),
    UNIQUE (normalized_hash),
    FOREIGN KEY(source_id) REFERENCES question_sources (id)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='经许可采集并经审核后用于模拟面试的题目及来源快照' COLLATE utf8mb4_0900_bin;

CREATE INDEX ix_question_items_match ON question_items (status, question_type, difficulty);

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

CREATE TABLE reconciliation_batches (
    id VARCHAR(36) NOT NULL COMMENT '记录唯一标识（UUID）',
    created_at DATETIME(6) NOT NULL COMMENT '创建时间（UTC）',
    updated_at DATETIME(6) NOT NULL COMMENT '更新时间（UTC）',
    channel VARCHAR(16) NOT NULL COMMENT '渠道：WECHAT/ALIPAY/DEV',
    bill_date VARCHAR(10) NOT NULL COMMENT '账单日期 YYYY-MM-DD（运营时区）',
    status VARCHAR(24) NOT NULL COMMENT '状态：MATCHED/DIFFERENCES',
    total_rows INTEGER NOT NULL COMMENT '导入账单行数',
    difference_count INTEGER NOT NULL COMMENT '未匹配条目数',
    created_by VARCHAR(36) NOT NULL COMMENT '导入管理员 ID',
    PRIMARY KEY (id),
    FOREIGN KEY(created_by) REFERENCES admin_users (id)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='导入渠道账单后与业务订单核对，不伪造渠道拉单' COLLATE utf8mb4_0900_bin;

CREATE INDEX ix_reconciliation_batches_created_at ON reconciliation_batches (created_at);

CREATE TABLE referral_registrations (
    id VARCHAR(36) NOT NULL COMMENT '记录唯一标识（UUID）',
    created_at DATETIME(6) NOT NULL COMMENT '创建时间（UTC）',
    updated_at DATETIME(6) NOT NULL COMMENT '最后变更时间（UTC）',
    invitee_id BIGINT NOT NULL COMMENT '验证邮箱并成功注册的受邀用户 ID；BIGINT数字编号，关联users.id',
    inviter_id BIGINT NOT NULL COMMENT '邀请人用户 ID；BIGINT数字编号，关联users.id',
    config_version INTEGER NOT NULL COMMENT '注册时邀请规则版本，0表示系统默认版本',
    threshold INTEGER NOT NULL COMMENT '注册时门槛快照，单位人',
    inviter_rewards JSON NOT NULL COMMENT '注册时邀请人奖励次数组合快照',
    invitee_rewards JSON NOT NULL COMMENT '注册时受邀人奖励次数组合快照',
    PRIMARY KEY (id),
    UNIQUE (invitee_id),
    FOREIGN KEY(invitee_id) REFERENCES users (id),
    FOREIGN KEY(inviter_id) REFERENCES users (id)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='有效邀请注册记录；一名新用户仅归因一次，规则取注册时配置快照' COLLATE utf8mb4_0900_bin;

CREATE INDEX ix_referral_inviter_version ON referral_registrations (inviter_id, config_version);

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

CREATE TABLE sms_channels (
    id VARCHAR(36) NOT NULL COMMENT '记录ID：通道固定default，其余为UUID',
    created_at DATETIME(6) NOT NULL COMMENT '创建时间（UTC）',
    updated_at DATETIME(6) NOT NULL COMMENT '更新时间（UTC）',
    enabled BOOL NOT NULL COMMENT '是否开放短信账号业务；false时拒绝新发送，已发验证码仍按原有效期验证',
    assets JSON NOT NULL COMMENT '阿里云签名和模板列表快照；含审核状态、模板正文和绑定签名，不含用户手机号或验证码',
    synced_at DATETIME(6) COMMENT '最近一次成功从阿里云同步时间（UTC）',
    updated_by VARCHAR(36) COMMENT '最近同步或调整通道的管理员，关联admin_users.id；初始化为空',
    PRIMARY KEY (id),
    FOREIGN KEY(updated_by) REFERENCES admin_users (id)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='短信通道开关及阿里云签名/模板只读快照；不存AccessKey或Secret' COLLATE utf8mb4_0900_bin;

CREATE TABLE sms_template_configs (
    id VARCHAR(36) NOT NULL COMMENT '记录ID：通道固定default，其余为UUID',
    created_at DATETIME(6) NOT NULL COMMENT '创建时间（UTC）',
    updated_at DATETIME(6) NOT NULL COMMENT '更新时间（UTC）',
    purpose VARCHAR(24) NOT NULL COMMENT '用途：REGISTER=注册，LOGIN=登录，BIND_PHONE=首次绑定，CHANGE_PHONE=换绑，RESET_PASSWORD=重置密码',
    version INTEGER NOT NULL COMMENT '同用途从1递增的配置版本；与purpose联合唯一',
    enabled BOOL NOT NULL COMMENT '该用途是否允许发送验证码',
    sign_name VARCHAR(50) NOT NULL COMMENT '阿里云审核通过的签名名称',
    template_code VARCHAR(64) NOT NULL COMMENT '阿里云验证码模板Code，SMS_开头',
    code_variable VARCHAR(32) NOT NULL COMMENT '模板中的验证码变量名，不含${}，通常为code',
    template_params JSON NOT NULL COMMENT '除验证码外的固定模板变量键值；验证码不得在此配置',
    ttl_seconds INTEGER NOT NULL COMMENT '验证码有效时长，单位秒，60至300；实际不超过短信模板声明的5分钟',
    reason VARCHAR(500) NOT NULL COMMENT '管理员配置变更原因',
    created_by VARCHAR(36) NOT NULL COMMENT '发布配置的管理员ID，关联admin_users.id',
    PRIMARY KEY (id),
    CONSTRAINT uq_sms_purpose_version UNIQUE (purpose, version),
    CONSTRAINT ck_sms_ttl_seconds CHECK (ttl_seconds BETWEEN 60 AND 300),
    FOREIGN KEY(created_by) REFERENCES admin_users (id)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='短信业务用途与阿里云模板的版本化映射；取各用途最新版本，旧版本供已发送挑战追溯' COLLATE utf8mb4_0900_bin;

CREATE TABLE user_consents (
    user_id BIGINT NOT NULL COMMENT '所属用户 ID，关联 users.id，用于数据归属校验；BIGINT数字编号，关联users.id',
    consent_type VARCHAR(30) NOT NULL COMMENT '授权类型：PRIVACY/TERMS/AI_PROCESSING/MICROPHONE/CAMERA/SCREEN_CAPTURE；SUPPORT_REVIEW=后台人工审阅授权',
    policy_version VARCHAR(30) NOT NULL COMMENT '用户同意的隐私政策或协议版本号',
    revoked_at DATETIME(6) COMMENT '撤销授权时间（UTC）；为空表示尚未撤销',
    id VARCHAR(36) NOT NULL COMMENT '记录唯一标识（UUID，由应用生成）',
    created_at DATETIME(6) NOT NULL COMMENT '记录创建时间（UTC，精确到微秒，由应用写入）',
    updated_at DATETIME(6) NOT NULL COMMENT '记录最近更新时间（UTC，由应用在修改记录时刷新）',
    PRIMARY KEY (id),
    FOREIGN KEY(user_id) REFERENCES users (id)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='用户隐私、协议、AI 处理及录音录像授权记录' COLLATE utf8mb4_0900_bin;

CREATE INDEX ix_user_consents_user_id ON user_consents (user_id);

CREATE TABLE user_id_aliases (
    legacy_id VARCHAR(36) NOT NULL COMMENT '迁移前用户标识（UUID）；仅兼容旧令牌、链接及文件路径，不再作为业务主键',
    user_id BIGINT NOT NULL COMMENT '现行数字用户主键，关联users.id；每个旧标识仅对应一个用户',
    PRIMARY KEY (legacy_id),
    UNIQUE (user_id),
    CONSTRAINT fk_user_id_aliases_user_id_users FOREIGN KEY(user_id) REFERENCES users (id)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='用户旧标识兼容映射；业务主键及外键已统一为BIGINT数字编号' COLLATE utf8mb4_0900_bin;

CREATE TABLE wechat_identities (
    id VARCHAR(36) NOT NULL COMMENT '记录ID，UUID',
    created_at DATETIME(6) NOT NULL COMMENT '创建时间（UTC）',
    updated_at DATETIME(6) NOT NULL COMMENT '更新时间（UTC）',
    subject_hash VARCHAR(64) NOT NULL COMMENT '小程序AppID与微信openid的HMAC，唯一标识微信身份；不保存原始openid',
    app_id VARCHAR(80) NOT NULL COMMENT '微信小程序公开AppID，用于身份命名空间，不是AppSecret',
    user_id BIGINT COMMENT '已关联用户，BIGINT关联users.id；手机号注册完成前或注销清理后为空',
    PRIMARY KEY (id),
    UNIQUE (subject_hash),
    FOREIGN KEY(user_id) REFERENCES users (id)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='微信小程序身份与用户账号关联；新身份验证手机号前不创建用户、不发放权益' COLLATE utf8mb4_0900_bin;

CREATE INDEX ix_wechat_identities_user_id ON wechat_identities (user_id);

CREATE TABLE interviews (
    user_id BIGINT NOT NULL COMMENT '所属用户 ID，关联 users.id，用于数据归属校验；BIGINT数字编号，关联users.id',
    job_profile_id VARCHAR(36) NOT NULL COMMENT '目标岗位档案 ID，关联 job_profiles.id',
    resume_asset_id VARCHAR(36) COMMENT '可选简历解析记录 ID，关联 resume_assets.id',
    status VARCHAR(24) NOT NULL COMMENT '面试状态：DRAFT=草稿，PREPARING=准备中，READY=待开始，IN_PROGRESS=进行中，PAUSED=暂停，FINISHING=报告生成中，COMPLETED=完成，FAILED=准备失败，REPORT_FAILED=报告失败，CANCELLED=取消',
    mode VARCHAR(16) NOT NULL COMMENT '面试模式：TEXT=文字，VOICE=语音，VIDEO=视频',
    config_json JSON NOT NULL COMMENT '面试配置 JSON，含时长、难度、题数、语言、面试类型和追问/澄清上限',
    current_turn_no INTEGER NOT NULL COMMENT '当前轮次序号，从 1 开始；首题生成前为 0',
    version INTEGER NOT NULL COMMENT '乐观锁版本号；状态或轮次更新时递增，防止并发覆盖',
    started_at DATETIME(6) COMMENT '面试正式开始时间（UTC）；未开始时为空',
    ended_at DATETIME(6) COMMENT '面试结束或取消时间（UTC）；未结束时为空',
    paused_at DATETIME(6) COMMENT '本次暂停开始时间（UTC）；未暂停或恢复后为空',
    paused_seconds INTEGER NOT NULL COMMENT '累计暂停时长，单位秒；计算有效面试时间时扣除',
    prepare_task_id VARCHAR(36) COMMENT '面试计划与首题准备任务 ID，关联 outbox_events.id',
    report_task_id VARCHAR(36) COMMENT '最近一次报告生成任务 ID，关联 outbox_events.id',
    failure_code VARCHAR(80) COMMENT '最近一次准备或报告失败的业务错误码；成功后清空',
    deleted_at DATETIME(6) COMMENT '面试记录软删除时间（UTC）；未删除时为空',
    id VARCHAR(36) NOT NULL COMMENT '记录唯一标识（UUID，由应用生成）',
    created_at DATETIME(6) NOT NULL COMMENT '记录创建时间（UTC，精确到微秒，由应用写入）',
    updated_at DATETIME(6) NOT NULL COMMENT '记录最近更新时间（UTC，由应用在修改记录时刷新）',
    PRIMARY KEY (id),
    FOREIGN KEY(user_id) REFERENCES users (id),
    FOREIGN KEY(job_profile_id) REFERENCES job_profiles (id)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='一次模拟面试的配置、状态、当前轮次及起止时间' COLLATE utf8mb4_0900_bin;

CREATE INDEX ix_interviews_status ON interviews (status);

CREATE INDEX ix_interviews_user_created ON interviews (user_id, created_at);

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

CREATE TABLE order_product_snapshots (
    id VARCHAR(36) NOT NULL COMMENT '记录唯一标识（UUID）',
    created_at DATETIME(6) NOT NULL COMMENT '创建时间（UTC）',
    updated_at DATETIME(6) NOT NULL COMMENT '更新时间（UTC）',
    order_id VARCHAR(36) NOT NULL COMMENT '订单 ID，关联 orders.id',
    product_id VARCHAR(36) COMMENT '商品版本 ID；历史常量商品可空',
    snapshot_json JSON NOT NULL COMMENT 'SKU、版本、金额、币种和次数快照',
    PRIMARY KEY (id),
    CONSTRAINT uq_order_product_snapshot UNIQUE (order_id),
    FOREIGN KEY(order_id) REFERENCES orders (id),
    FOREIGN KEY(product_id) REFERENCES product_skus (id)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='订单创建时固化的商品价格和权益快照，发布新价不改历史订单' COLLATE utf8mb4_0900_bin;

CREATE INDEX ix_order_product_snapshots_created_at ON order_product_snapshots (created_at);

CREATE TABLE payment_transactions (
    id VARCHAR(36) NOT NULL COMMENT '支付记录ID，UUID',
    created_at DATETIME(6) NOT NULL COMMENT '创建时间（UTC）',
    updated_at DATETIME(6) NOT NULL COMMENT '更新时间（UTC）',
    order_id VARCHAR(36) NOT NULL COMMENT '本系统订单ID，唯一关联orders.id；一笔订单固定一种支付方式',
    out_trade_no VARCHAR(32) NOT NULL COMMENT '微信商户订单号，由订单UUID去连字符确定性生成，唯一且重试不变',
    method VARCHAR(16) NOT NULL COMMENT '微信支付方式：NATIVE=网页扫码，JSAPI=小程序原生支付',
    merchant_id VARCHAR(32) NOT NULL COMMENT '下单商户号快照，核对回调及主动查单，不随渠道配置变更',
    app_id VARCHAR(80) NOT NULL COMMENT '下单AppID快照；必须与商户号绑定，JSAPI须与付款人openid所属AppID一致',
    notify_url VARCHAR(500) NOT NULL COMMENT '下单时公开HTTPS回调地址快照；重试保持不变',
    description VARCHAR(127) NOT NULL COMMENT '下单商品名称快照，展示于微信账单，最多127字符',
    amount_minor INTEGER NOT NULL COMMENT '应付金额快照，单位人民币分，必须等于orders.amount_minor',
    currency VARCHAR(3) NOT NULL COMMENT '支付币种快照，固定CNY',
    status VARCHAR(16) NOT NULL COMMENT '状态：PENDING=待确认，SUCCEEDED=已支付到账，CLOSED=微信已确认关闭',
    request_encrypted LONGTEXT NOT NULL COMMENT '固定下单请求密文；JSAPI付款人openid仅加密保存，不向其他用户提供',
    result_encrypted LONGTEXT COMMENT '预支付结果密文，仅保存二维码链接或prepay_id，不保存密钥或原始回调',
    expires_at DATETIME(6) NOT NULL COMMENT '本次支付到期时间（UTC），创建后30分钟；到期不自行认定支付失败',
    transaction_id VARCHAR(64) COMMENT '微信支付交易号；回调或主动查单验签并核对后保存，唯一',
    PRIMARY KEY (id),
    UNIQUE (order_id),
    FOREIGN KEY(order_id) REFERENCES orders (id),
    UNIQUE (out_trade_no),
    UNIQUE (transaction_id)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='微信支付API v3交易及幂等上下文；商户私钥和API v3密钥不入库' COLLATE utf8mb4_0900_bin;

CREATE TABLE promotion_attributions (
    id VARCHAR(36) NOT NULL COMMENT '记录唯一标识（UUID）',
    created_at DATETIME(6) NOT NULL COMMENT '创建时间（UTC）',
    updated_at DATETIME(6) NOT NULL COMMENT '最后变更时间（UTC）',
    user_id BIGINT NOT NULL COMMENT '被推广注册的用户 ID；BIGINT数字编号，关联users.id',
    link_id VARCHAR(36) NOT NULL COMMENT '推广链接 ID',
    PRIMARY KEY (id),
    UNIQUE (user_id),
    FOREIGN KEY(user_id) REFERENCES users (id),
    FOREIGN KEY(link_id) REFERENCES promotion_links (id)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='新注册用户的推广归因，账号唯一且不能在购买时改写' COLLATE utf8mb4_0900_bin;

CREATE TABLE promotion_commissions (
    id VARCHAR(36) NOT NULL COMMENT '记录唯一标识（UUID）',
    created_at DATETIME(6) NOT NULL COMMENT '创建时间（UTC）',
    updated_at DATETIME(6) NOT NULL COMMENT '最后变更时间（UTC）',
    order_id VARCHAR(36) NOT NULL COMMENT '产生佣金的订单 ID',
    link_id VARCHAR(36) NOT NULL COMMENT '归属推广链接 ID',
    rate_bps INTEGER NOT NULL COMMENT '订单创建时固化的佣金比例（基点）',
    amount_minor INTEGER NOT NULL COMMENT '佣金金额（人民币分），按订单实付乘比例向下取整',
    status VARCHAR(16) NOT NULL COMMENT '应计状态：ACCRUED=已计提，REVERSED=退款已冲销，SETTLED=已线下打款',
    reversed_at DATETIME(6) COMMENT '退款冲销时间（UTC）',
    settled_at DATETIME(6) COMMENT '线下打款结算时间（UTC）',
    PRIMARY KEY (id),
    UNIQUE (order_id),
    FOREIGN KEY(order_id) REFERENCES orders (id),
    FOREIGN KEY(link_id) REFERENCES promotion_links (id)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='订单分佣应计台账；订单唯一，退款冲销，不执行真实转账' COLLATE utf8mb4_0900_bin;

CREATE TABLE question_company_links (
    id VARCHAR(36) NOT NULL COMMENT '题目与公司的关联主键 ID',
    question_id VARCHAR(36) NOT NULL COMMENT '题目 ID，关联 question_items.id',
    company_id VARCHAR(36) NOT NULL COMMENT '公司 ID，关联 interview_companies.id',
    association_type VARCHAR(24) NOT NULL COMMENT '关联依据：PUBLIC_REPORT=公开面经自述，OFFICIAL=官方公开，UNVERIFIED=待核验',
    evidence_url VARCHAR(1500) NOT NULL COMMENT '公司关联证据原始链接；不是企业官方确认凭证',
    created_at DATETIME(6) NOT NULL COMMENT '创建时间 UTC，精度微秒',
    updated_at DATETIME(6) NOT NULL COMMENT '更新时间 UTC，精度微秒',
    PRIMARY KEY (id),
    CONSTRAINT ux_question_company_pair UNIQUE (question_id, company_id),
    FOREIGN KEY(question_id) REFERENCES question_items (id),
    FOREIGN KEY(company_id) REFERENCES interview_companies (id)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='题目与公司多对多关联及来源依据；不表示企业内部官方题库' COLLATE utf8mb4_0900_bin;

CREATE INDEX ix_question_company_company ON question_company_links (company_id, question_id);

CREATE TABLE question_position_links (
    id VARCHAR(36) NOT NULL COMMENT '题目岗位关联主键 ID',
    question_id VARCHAR(36) NOT NULL COMMENT '题目 ID，关联 question_items.id',
    position_id VARCHAR(36) NOT NULL COMMENT '适用岗位 ID，关联 interview_positions.id',
    created_at DATETIME(6) NOT NULL COMMENT '创建时间 UTC，精度微秒',
    PRIMARY KEY (id),
    CONSTRAINT ux_question_position_pair UNIQUE (question_id, position_id),
    FOREIGN KEY(question_id) REFERENCES question_items (id),
    FOREIGN KEY(position_id) REFERENCES interview_positions (id)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='题目适用岗位多对多关联；用于模拟面试强制过滤' COLLATE utf8mb4_0900_bin;

CREATE INDEX ix_question_position_position ON question_position_links (position_id, question_id);

CREATE TABLE question_practice_sessions (
    id VARCHAR(36) NOT NULL COMMENT '业务记录ID（UUID）',
    created_at DATETIME(6) NOT NULL COMMENT '创建时间（UTC）',
    updated_at DATETIME(6) NOT NULL COMMENT '最后更新时间（UTC）',
    user_id BIGINT NOT NULL COMMENT '所属用户数字ID，关联users.id；从10000000开始',
    question_id VARCHAR(36) NOT NULL COMMENT '练习题目ID，关联question_items.id',
    company_id VARCHAR(36) NOT NULL COMMENT '本次选择的公司ID，关联interview_companies.id；必须存在已核验题目关联',
    status VARCHAR(24) NOT NULL COMMENT '会话状态：IN_PROGRESS=作答中，FINISHING=后台生成复盘，REPORT_FAILED=复盘失败可重试，COMPLETED=已评分，CANCELLED=已清除；统一状态机迁移',
    max_rounds INTEGER NOT NULL COMMENT '创建时规则快照的最多总作答轮数，包含首问；1至3轮',
    rule_version INTEGER NOT NULL COMMENT '创建会话时适用的实操规则版本号',
    content_encrypted LONGTEXT NOT NULL COMMENT '加密会话快照，包含题目、逐轮问题及回答、语音转写缓存；仅所属用户可访问',
    report_encrypted LONGTEXT COMMENT '加密单题多维评分、回答证据、优缺点与训练建议；完成前为空',
    completed_at DATETIME(6) COMMENT '完成评分时间（UTC）；未完成为空',
    report_task_id VARCHAR(36) COMMENT '当前单题复盘生成任务ID，关联outbox_events.id；重试沿用任务，重新生成创建新任务',
    PRIMARY KEY (id),
    CONSTRAINT ck_practice_session_rounds CHECK (max_rounds BETWEEN 1 AND 3),
    FOREIGN KEY(user_id) REFERENCES users (id),
    FOREIGN KEY(question_id) REFERENCES question_items (id),
    FOREIGN KEY(company_id) REFERENCES interview_companies (id),
    CONSTRAINT fk_practice_report_task FOREIGN KEY(report_task_id) REFERENCES outbox_events (id)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='按公司选择的单题实操会话；支持文字及语音、最多三轮作答、独立评分' COLLATE utf8mb4_0900_bin;

CREATE INDEX ix_practice_owner_question ON question_practice_sessions (user_id, question_id, status);

CREATE INDEX ix_question_practice_sessions_user_id ON question_practice_sessions (user_id);

CREATE TABLE question_source_entries (
    id VARCHAR(36) NOT NULL COMMENT '公司题库来源条目主键 ID',
    source_id VARCHAR(36) NOT NULL COMMENT '采集来源 ID，关联 question_sources.id',
    company_id VARCHAR(36) NOT NULL COMMENT '所属公司 ID，关联 interview_companies.id',
    question_id VARCHAR(36) COMMENT '已授权题目 ID，关联 question_items.id；仅来源索引时为空',
    title VARCHAR(500) NOT NULL COMMENT '原始页面或文件标题元数据；不保存受限题目正文',
    source_url VARCHAR(1500) NOT NULL COMMENT '原始资料、公开面经或文件的 HTTPS 链接',
    source_path VARCHAR(1000) NOT NULL COMMENT '仓库文件路径或公开页面唯一标识',
    source_revision VARCHAR(100) COMMENT 'Git提交或文件SHA；静态页面目录可为空',
    content_scope VARCHAR(24) NOT NULL COMMENT '保存范围：METADATA_ONLY=标题链接，QUESTION_TEXT=获准题目',
    license_type VARCHAR(100) NOT NULL COMMENT '该条目许可快照；UNKNOWN表示尚未取得明确授权',
    attribution VARCHAR(300) NOT NULL COMMENT '原始作者或资料整理者署名',
    fingerprint VARCHAR(64) NOT NULL COMMENT '来源、路径、公司和题目标识的SHA-256；保证重复采集幂等',
    created_at DATETIME(6) NOT NULL COMMENT '创建时间 UTC，精度微秒',
    updated_at DATETIME(6) NOT NULL COMMENT '更新时间 UTC，精度微秒',
    PRIMARY KEY (id),
    FOREIGN KEY(source_id) REFERENCES question_sources (id),
    FOREIGN KEY(company_id) REFERENCES interview_companies (id),
    FOREIGN KEY(question_id) REFERENCES question_items (id),
    UNIQUE (fingerprint)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='公司题库来源与授权范围索引；无授权来源只保存标题和链接' COLLATE utf8mb4_0900_bin;

CREATE INDEX ix_question_source_entries_company ON question_source_entries (company_id, content_scope);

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

CREATE TABLE reconciliation_items (
    id VARCHAR(36) NOT NULL COMMENT '记录唯一标识（UUID）',
    created_at DATETIME(6) NOT NULL COMMENT '创建时间（UTC）',
    updated_at DATETIME(6) NOT NULL COMMENT '更新时间（UTC）',
    batch_id VARCHAR(36) NOT NULL COMMENT '关联对账批次 ID',
    order_id VARCHAR(36) NOT NULL COMMENT '账单提供的订单 ID；可为不存在的订单',
    difference_type VARCHAR(40) NOT NULL COMMENT '差异：MISSING_PLATFORM/MISSING_CHANNEL/AMOUNT/STATUS/DUPLICATE',
    amount_minor INTEGER NOT NULL COMMENT '渠道账单金额（人民币分）',
    status VARCHAR(24) NOT NULL COMMENT '工单状态：OPEN/RESOLVED',
    resolution VARCHAR(500) COMMENT '处理结论',
    PRIMARY KEY (id),
    FOREIGN KEY(batch_id) REFERENCES reconciliation_batches (id)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='对账差异工单；不直接修改订单金额' COLLATE utf8mb4_0900_bin;

CREATE INDEX ix_reconciliation_items_created_at ON reconciliation_items (created_at);

CREATE TABLE refund_requests (
    id VARCHAR(36) NOT NULL COMMENT '记录唯一标识（UUID）',
    created_at DATETIME(6) NOT NULL COMMENT '创建时间（UTC）',
    updated_at DATETIME(6) NOT NULL COMMENT '更新时间（UTC）',
    order_id VARCHAR(36) NOT NULL COMMENT '目标订单 ID',
    applicant_id VARCHAR(36) NOT NULL COMMENT '申请管理员 ID',
    approval_id VARCHAR(36) COMMENT '关联审批 ID',
    amount_minor INTEGER NOT NULL COMMENT '退款金额（人民币分）',
    reason VARCHAR(500) NOT NULL COMMENT '退款原因',
    status VARCHAR(24) NOT NULL COMMENT '状态：PENDING/APPROVED/REJECTED/SUCCEEDED',
    provider_refund_no VARCHAR(120) COMMENT '渠道退款流水；dev 前缀仅为开发模拟',
    PRIMARY KEY (id),
    FOREIGN KEY(order_id) REFERENCES orders (id),
    FOREIGN KEY(applicant_id) REFERENCES admin_users (id),
    FOREIGN KEY(approval_id) REFERENCES admin_approval_requests (id)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='全额退款申请及双人审批；到账结果必须由渠道确认' COLLATE utf8mb4_0900_bin;

CREATE INDEX ix_refund_requests_created_at ON refund_requests (created_at);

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

CREATE TABLE sms_challenges (
    id VARCHAR(36) NOT NULL COMMENT '记录ID：通道固定default，其余为UUID',
    created_at DATETIME(6) NOT NULL COMMENT '创建时间（UTC）',
    updated_at DATETIME(6) NOT NULL COMMENT '更新时间（UTC）',
    request_key_hash VARCHAR(64) NOT NULL COMMENT '发送请求幂等键的HMAC，全局唯一',
    request_hash VARCHAR(64) NOT NULL COMMENT '发送目标、用途、角色和操作用户的HMAC，防止幂等键被换参复用',
    phone_hash VARCHAR(64) NOT NULL COMMENT '规范化中国大陆手机号的HMAC，用于身份限定和持久化发信限额',
    phone_encrypted LONGTEXT COMMENT '接收手机号密文；管理台仅展示掩码，注销时清除',
    ip_hash VARCHAR(64) NOT NULL COMMENT '发送来源IP的HMAC，用于跨进程持久化限流，不保存明文IP',
    purpose VARCHAR(24) NOT NULL COMMENT '限定用途：REGISTER/LOGIN/BIND_PHONE/CHANGE_PHONE/RESET_PASSWORD',
    phone_role VARCHAR(12) NOT NULL COMMENT '号码角色：TARGET=目标号码；CURRENT=换绑时验证当前已绑定号码',
    user_id BIGINT COMMENT '绑定/换绑操作用户，关联users.id；公开登录注册发送时为空',
    auth_version INTEGER NOT NULL COMMENT '绑定/换绑发信时的用户会话版本快照，其他用途为0',
    config_id VARCHAR(36) NOT NULL COMMENT '发送采用的模板配置版本ID，关联sms_template_configs.id',
    code_hash VARCHAR(64) NOT NULL COMMENT '验证码和挑战ID绑定的HMAC，不保存明文验证码',
    status VARCHAR(16) NOT NULL COMMENT '状态：SENDING=发送中，SENT=已提交，UNKNOWN=提交结果未知，FAILED=拒绝，USED=已消费，LOCKED=失败锁定，SUPERSEDED=被新码替代，ERASED=已注销',
    attempts INTEGER NOT NULL COMMENT '错误验证码累计次数，最多5次；错误请求事务结束后仍持久化',
    expires_at DATETIME(6) NOT NULL COMMENT '验证码到期时间（UTC），创建时冻结，配置变更不延长',
    used_at DATETIME(6) COMMENT '成功消费时间（UTC）；未消费为空',
    biz_id VARCHAR(100) COMMENT '阿里云发送回执ID；用于查询提交结果，不代表终端送达',
    error_code VARCHAR(80) COMMENT '脱敏后的本系统发送错误码；无供应商原始错误或签名请求',
    consume_key_hash VARCHAR(64) COMMENT '成功账号操作幂等键HMAC；仅同键同参允许重取已提交结果',
    consume_request_hash VARCHAR(64) COMMENT '成功账号操作完整参数的HMAC，不保存密码或明文验证码',
    result_encrypted LONGTEXT COMMENT '账号操作成功结果密文，用于幂等恢复；含令牌，不对管台展示，注销时清除',
    context_hash VARCHAR(64) COMMENT '验证码验证场景HMAC；微信注册关联待注册凭证，普通Web验证码为空，禁止跨场景消费',
    PRIMARY KEY (id),
    CONSTRAINT ck_sms_attempts CHECK (attempts BETWEEN 0 AND 5),
    UNIQUE (request_key_hash),
    FOREIGN KEY(user_id) REFERENCES users (id),
    FOREIGN KEY(config_id) REFERENCES sms_template_configs (id)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='持久化验证码挑战、发送幂等和尝试次数；明文验证码不落库，供应商超时不自动重发' COLLATE utf8mb4_0900_bin;

CREATE INDEX ix_sms_ip_created ON sms_challenges (ip_hash, created_at);

CREATE INDEX ix_sms_owner_created ON sms_challenges (user_id, created_at);

CREATE INDEX ix_sms_phone_created ON sms_challenges (phone_hash, created_at);

CREATE TABLE wechat_login_requests (
    id VARCHAR(36) NOT NULL COMMENT '记录ID，UUID',
    created_at DATETIME(6) NOT NULL COMMENT '创建时间（UTC）',
    updated_at DATETIME(6) NOT NULL COMMENT '更新时间（UTC）',
    request_key_hash VARCHAR(64) NOT NULL COMMENT '微信登录幂等键HMAC，唯一；旧客户端未传键时使用code的HMAC派生',
    request_hash VARCHAR(64) NOT NULL COMMENT '登录code及展示昵称的请求HMAC，同键换参拒绝',
    identity_id VARCHAR(36) COMMENT '微信身份关联，关联wechat_identities.id；兑换code前为空',
    ticket_hash VARCHAR(64) COMMENT '待手机号注册凭证HMAC，唯一；原始凭证仅通过加密回执恢复',
    ip_hash VARCHAR(64) COMMENT '请求来源IP的HMAC，用于持久化限流；不保存明文IP，注销清理后为空',
    status VARCHAR(24) NOT NULL COMMENT '状态：EXCHANGING=兑换中，PHONE_REQUIRED=待验证手机号，AUTHENTICATED=已有用户登录，COMPLETED=手机号注册完成，FAILED=失败',
    error_code VARCHAR(64) COMMENT '失败业务错误码，不保存微信密钥、原始响应或用户资料',
    result_encrypted LONGTEXT COMMENT '登录或待注册结果密文；可能含短期凭证或用户令牌，注销后清除',
    expires_at DATETIME(6) NOT NULL COMMENT '请求幂等回执与待注册凭证的失效时间（UTC），默认10分钟',
    completed_at DATETIME(6) COMMENT '完成已有用户登录或手机号注册的时间（UTC）',
    PRIMARY KEY (id),
    UNIQUE (request_key_hash),
    FOREIGN KEY(identity_id) REFERENCES wechat_identities (id),
    UNIQUE (ticket_hash)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='微信登录请求、短期待注册凭证及加密幂等回执；不保存微信code或session_key明文' COLLATE utf8mb4_0900_bin;

CREATE INDEX ix_wechat_login_ip_time ON wechat_login_requests (ip_hash, created_at);

CREATE INDEX ix_wechat_login_requests_identity_id ON wechat_login_requests (identity_id);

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

CREATE TABLE feedback (
    user_id BIGINT COMMENT '反馈提交用户，BIGINT关联users.id；已登录记录真实UID，匿名反馈为空，不创建虚拟账号',
    interview_id VARCHAR(36) COMMENT '反馈涉及的面试 ID；通用反馈可为空',
    category VARCHAR(30) NOT NULL COMMENT '反馈类目：FUNCTION=功能异常，ACCOUNT=账号登录，CONTENT=面试题目，REPORT=复盘报告，BILLING=权益支付，PRIVACY=隐私问题，SUGGESTION=体验建议，OTHER=其他',
    content_encrypted LONGTEXT NOT NULL COMMENT '加密保存的用户反馈、纠错或申诉内容',
    status VARCHAR(30) NOT NULL COMMENT '处理状态：OPEN=待处理，RESOLVED=处理完成，REJECTED=无需处理；历史IN_REVIEW归入待处理',
    reply_encrypted LONGTEXT COMMENT '加密保存的管理员处理回复；尚未回复时为空',
    id VARCHAR(36) NOT NULL COMMENT '记录唯一标识（UUID，由应用生成）',
    created_at DATETIME(6) NOT NULL COMMENT '记录创建时间（UTC，精确到微秒，由应用写入）',
    updated_at DATETIME(6) NOT NULL COMMENT '记录最近更新时间（UTC，由应用在修改记录时刷新）',
    page_path VARCHAR(300) COMMENT '用户提交反馈所在页面的相对路径；不含查询参数或片段，历史反馈为空，不能作为可信业务身份',
    submission_key_hash VARCHAR(64) COMMENT '提交幂等键与真实用户或匿名范围绑定的HMAC；唯一索引uq_feedback_submission_key，旧接口无键时为空',
    submission_hash VARCHAR(64) COMMENT '反馈提交参数及真实用户身份的HMAC，用于拒绝同幂等键换参；不保存反馈明文',
    ip_hash VARCHAR(64) COMMENT '提交来源IP的HMAC，用于匿名反馈持久化频控，不保存明文IP；历史记录为空',
    PRIMARY KEY (id),
    FOREIGN KEY(user_id) REFERENCES users (id),
    FOREIGN KEY(interview_id) REFERENCES interviews (id)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='用户反馈、报告纠错、申诉及管理员处理回复' COLLATE utf8mb4_0900_bin;

CREATE INDEX ix_feedback_user_id ON feedback (user_id);

CREATE UNIQUE INDEX uq_feedback_submission_key ON feedback (submission_key_hash);

CREATE TABLE interview_plans (
    interview_id VARCHAR(36) NOT NULL COMMENT '所属面试 ID，关联 interviews.id；每场面试一份计划',
    plan_encrypted LONGTEXT NOT NULL COMMENT '加密面试计划 JSON，含主问题、考察维度、JD 证据及简历关联',
    prompt_version VARCHAR(30) NOT NULL COMMENT '生成计划使用的提示词版本号',
    model_name VARCHAR(100) NOT NULL COMMENT '生成计划使用的模型名称；mock 表示开发模拟供应商',
    id VARCHAR(36) NOT NULL COMMENT '记录唯一标识（UUID，由应用生成）',
    created_at DATETIME(6) NOT NULL COMMENT '记录创建时间（UTC，精确到微秒，由应用写入）',
    updated_at DATETIME(6) NOT NULL COMMENT '记录最近更新时间（UTC，由应用在修改记录时刷新）',
    PRIMARY KEY (id),
    UNIQUE (interview_id),
    FOREIGN KEY(interview_id) REFERENCES interviews (id)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='结合岗位、简历和配置生成的个性化面试计划' COLLATE utf8mb4_0900_bin;

CREATE TABLE interview_reports (
    interview_id VARCHAR(36) NOT NULL COMMENT '所属面试 ID，关联 interviews.id',
    report_version INTEGER NOT NULL COMMENT '报告版本号，从 1 递增；重新生成保留旧版本',
    overall_score JSON COMMENT '综合得分（0～100）；证据不足或模拟环境时为 JSON null',
    content_encrypted LONGTEXT NOT NULL COMMENT '加密完整报告 JSON，含维度评分、逐题证据、建议和原始轮次快照',
    prompt_version VARCHAR(30) NOT NULL COMMENT '生成报告使用的提示词与评分规则版本号',
    model_name VARCHAR(100) NOT NULL COMMENT '生成报告使用的模型名称；mock 表示开发模拟供应商',
    id VARCHAR(36) NOT NULL COMMENT '记录唯一标识（UUID，由应用生成）',
    created_at DATETIME(6) NOT NULL COMMENT '记录创建时间（UTC，精确到微秒，由应用写入）',
    updated_at DATETIME(6) NOT NULL COMMENT '记录最近更新时间（UTC，由应用在修改记录时刷新）',
    PRIMARY KEY (id),
    UNIQUE (interview_id, report_version),
    FOREIGN KEY(interview_id) REFERENCES interviews (id)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='按版本保存的面试评估报告及综合评分' COLLATE utf8mb4_0900_bin;

CREATE INDEX ix_interview_reports_interview_id ON interview_reports (interview_id);

CREATE TABLE interview_turns (
    interview_id VARCHAR(36) NOT NULL COMMENT '所属面试 ID，关联 interviews.id',
    turn_no INTEGER NOT NULL COMMENT '场内轮次序号，从 1 开始；与 interview_id 组合唯一',
    parent_turn_id VARCHAR(36) COMMENT '被追问或澄清的上一轮 ID；主问题为空',
    turn_type VARCHAR(24) NOT NULL COMMENT '题目类型：QUESTION=主问题，FOLLOW_UP=追问，CLARIFICATION=澄清，SUPPLEMENT=用户主动补充上一轮回答，按原问题合并上下文且保留独立回答证据',
    main_index INTEGER NOT NULL COMMENT '对应主问题在计划中的下标，从 0 开始；追问和澄清沿用原主问题下标',
    competency VARCHAR(120) NOT NULL COMMENT '本轮问题考察的岗位能力维度',
    question_encrypted LONGTEXT NOT NULL COMMENT '加密保存的 AI 提问文本',
    question_asset_id VARCHAR(36) COMMENT 'AI 提问 TTS 语音资产 ID，关联 media_assets.id；文字模式可为空',
    answer_asset_id VARCHAR(36) COMMENT '回答的首段音视频资产 ID；文字回答为空，多段完整列表记录在任务载荷中',
    transcript_encrypted LONGTEXT COMMENT '加密回答文本：用户文字输入或 ASR 语音转写，多段回答按顺序合并',
    confidence JSON COMMENT 'ASR 置信度（0～1），文字回答为 1；供应商未提供置信度时为 null',
    decision_encrypted LONGTEXT COMMENT '加密 AI 决策 JSON，含追问/下一题/澄清/结束、原因和回答摘要',
    status VARCHAR(24) NOT NULL COMMENT '轮次状态：WAITING_ANSWER=待回答，SUBMITTED=已提交待处理，COMPLETED=处理完成，FAILED=处理失败，DELETED=已删除',
    task_id VARCHAR(36) COMMENT '回答转写与分析任务 ID，关联 outbox_events.id',
    id VARCHAR(36) NOT NULL COMMENT '记录唯一标识（UUID，由应用生成）',
    created_at DATETIME(6) NOT NULL COMMENT '记录创建时间（UTC，精确到微秒，由应用写入）',
    updated_at DATETIME(6) NOT NULL COMMENT '记录最近更新时间（UTC，由应用在修改记录时刷新）',
    PRIMARY KEY (id),
    UNIQUE (interview_id, turn_no),
    FOREIGN KEY(interview_id) REFERENCES interviews (id),
    FOREIGN KEY(parent_turn_id) REFERENCES interview_turns (id)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='面试主问题、追问、澄清及对应回答和 AI 决策' COLLATE utf8mb4_0900_bin;

CREATE INDEX ix_interview_turns_interview_id ON interview_turns (interview_id);

CREATE TABLE media_assets (
    user_id BIGINT NOT NULL COMMENT '所属用户 ID，关联 users.id，用于数据归属校验；BIGINT数字编号，关联users.id',
    interview_id VARCHAR(36) COMMENT '关联面试 ID；独立简历或 JD 图片可为空',
    turn_id VARCHAR(36) COMMENT '关联面试轮次 ID；独立文件可为空，分段录像共用同一轮次',
    media_type VARCHAR(24) NOT NULL COMMENT '媒体用途：AUDIO=回答录音，VIDEO=回答录像，RESUME=简历，JD_IMAGE=岗位图片，TTS=提问语音',
    object_key VARCHAR(500) NOT NULL COMMENT '私有对象存储中的唯一文件键，不是永久公开下载地址',
    filename VARCHAR(200) NOT NULL COMMENT '上传或生成文件的名称，包含文件扩展名',
    mime_type VARCHAR(120) NOT NULL COMMENT '文件 MIME 类型，例如 audio/wav、video/mp4、application/pdf',
    size_bytes BIGINT NOT NULL COMMENT '文件大小，单位字节；完成上传时与实际对象大小核对',
    duration_ms INTEGER COMMENT '音视频实际时长，单位毫秒；非音视频文件可为空',
    checksum VARCHAR(64) COMMENT '文件 SHA-256 校验值，用于内容完整性核验',
    etag VARCHAR(128) COMMENT '对象存储返回的 ETag，用于上传校验和条件复制',
    status VARCHAR(24) NOT NULL COMMENT '媒体状态：PENDING_UPLOAD=待上传，READY=可用，DELETING=删除中，DELETED=已删除；过期可由 expires_at 判断',
    expires_at DATETIME(6) NOT NULL COMMENT '文件保留截止时间（UTC），到期禁止访问并安排清理',
    deleted_at DATETIME(6) COMMENT '文件删除完成时间（UTC）；未删除时为空',
    id VARCHAR(36) NOT NULL COMMENT '记录唯一标识（UUID，由应用生成）',
    created_at DATETIME(6) NOT NULL COMMENT '记录创建时间（UTC，精确到微秒，由应用写入）',
    updated_at DATETIME(6) NOT NULL COMMENT '记录最近更新时间（UTC，由应用在修改记录时刷新）',
    practice_session_id VARCHAR(36) COMMENT '真题练习录音所属作答会话ID，关联question_practice_sessions.id；其他媒体为空',
    PRIMARY KEY (id),
    FOREIGN KEY(user_id) REFERENCES users (id),
    FOREIGN KEY(interview_id) REFERENCES interviews (id),
    UNIQUE (object_key),
    CONSTRAINT fk_media_practice_session FOREIGN KEY(practice_session_id) REFERENCES question_practice_sessions (id)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='简历、录音、录像及提问语音的对象存储元数据，不保存文件二进制' COLLATE utf8mb4_0900_bin;

CREATE INDEX ix_media_assets_expires_at ON media_assets (expires_at);

CREATE INDEX ix_media_assets_interview_id ON media_assets (interview_id);

CREATE INDEX ix_media_assets_user_id ON media_assets (user_id);

CREATE TABLE quality_review_tasks (
    id VARCHAR(36) NOT NULL COMMENT '记录唯一标识（UUID）',
    created_at DATETIME(6) NOT NULL COMMENT '创建时间（UTC）',
    updated_at DATETIME(6) NOT NULL COMMENT '更新时间（UTC）',
    interview_id VARCHAR(36) NOT NULL COMMENT '关联面试 ID',
    assignee_id VARCHAR(36) NOT NULL COMMENT '受派管理员 ID',
    created_by VARCHAR(36) NOT NULL COMMENT '创建管理员 ID',
    reason VARCHAR(500) NOT NULL COMMENT '抽检原因及关联工单',
    status VARCHAR(24) NOT NULL COMMENT '状态：PENDING/IN_REVIEW/COMPLETED/NEEDS_FIX',
    tags JSON NOT NULL COMMENT '问题标签数组',
    conclusion VARCHAR(2000) COMMENT '处理结论',
    PRIMARY KEY (id),
    FOREIGN KEY(interview_id) REFERENCES interviews (id),
    FOREIGN KEY(assignee_id) REFERENCES admin_users (id),
    FOREIGN KEY(created_by) REFERENCES admin_users (id)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='授权质检样本与问题处理任务，限定审阅人资源范围' COLLATE utf8mb4_0900_bin;

CREATE INDEX ix_quality_review_tasks_created_at ON quality_review_tasks (created_at);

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

CREATE TABLE usage_ledger (
    user_id BIGINT NOT NULL COMMENT '所属用户 ID，关联 users.id，用于数据归属校验；BIGINT数字编号，关联users.id',
    interview_id VARCHAR(36) COMMENT '关联面试 ID；注册赠送、购买或退款可为空',
    usage_type VARCHAR(30) NOT NULL COMMENT '账本类型：WELCOME=注册赠送，INTERVIEW=面试额度，PURCHASE=购买，REFUND=退款',
    quantity INTEGER NOT NULL COMMENT '额度变动次数；增加为正、扣减为负，预占释放由 status 表示',
    amount_minor BIGINT NOT NULL COMMENT '对应金额，单位人民币分；购买为正、退款为负，无金额变动为 0',
    status VARCHAR(24) NOT NULL COMMENT '额度状态：GRANTED=已发放，RESERVED=已预占，CONSUMED=已消费，RELEASED=已释放，REFUNDED=已退款',
    idempotency_key VARCHAR(200) NOT NULL COMMENT '全局唯一账本幂等键，用于防止重复发放、扣费或退款',
    id VARCHAR(36) NOT NULL COMMENT '记录唯一标识（UUID，由应用生成）',
    created_at DATETIME(6) NOT NULL COMMENT '记录创建时间（UTC，精确到微秒，由应用写入）',
    updated_at DATETIME(6) NOT NULL COMMENT '记录最近更新时间（UTC，由应用在修改记录时刷新）',
    PRIMARY KEY (id),
    FOREIGN KEY(user_id) REFERENCES users (id),
    FOREIGN KEY(interview_id) REFERENCES interviews (id),
    UNIQUE (idempotency_key)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='面试额度预占、消费、释放、购买及退款账本' COLLATE utf8mb4_0900_bin;

CREATE INDEX ix_usage_ledger_interview_id ON usage_ledger (interview_id);

CREATE INDEX ix_usage_ledger_user_id ON usage_ledger (user_id);

CREATE TABLE ai_call_logs (
    user_id BIGINT NOT NULL COMMENT '所属用户 ID，关联 users.id，用于数据归属校验；BIGINT数字编号，关联users.id',
    interview_id VARCHAR(36) COMMENT '关联面试 ID；独立岗位或简历解析调用可为空',
    turn_id VARCHAR(36) COMMENT '关联轮次 ID；非逐题调用或新轮次回滚时可为空',
    provider VARCHAR(40) NOT NULL COMMENT 'AI 适配器类型，例如 mock、http、compatible',
    model VARCHAR(100) NOT NULL COMMENT '本次调用使用的实际模型名称',
    call_type VARCHAR(30) NOT NULL COMMENT '调用用途：job=岗位解析，resume=简历解析，plan=计划，decision=追问决策，report=报告，asr=转写，tts=语音合成',
    input_tokens INTEGER NOT NULL COMMENT '本次调用的输入 Token 数；供应商未计量时为 0',
    output_tokens INTEGER NOT NULL COMMENT '本次调用的输出 Token 数；供应商未计量时为 0',
    latency_ms INTEGER NOT NULL COMMENT '本次供应商调用耗时，单位毫秒',
    cost_microunits BIGINT NOT NULL COMMENT 'AI 调用成本，单位人民币微元（1 元=1000000 微元）；按网关账单或配置费率计价',
    units JSON COMMENT '额外用量 JSON，可含 ASR 毫秒数、TTS 字符数及成本来源',
    status VARCHAR(24) NOT NULL COMMENT '调用结果：SUCCEEDED=成功，FAILED=失败；重试逐次记录',
    request_id VARCHAR(80) COMMENT '触发此次调用的 HTTP 请求追踪 ID',
    id VARCHAR(36) NOT NULL COMMENT '记录唯一标识（UUID，由应用生成）',
    created_at DATETIME(6) NOT NULL COMMENT '记录创建时间（UTC，精确到微秒，由应用写入）',
    updated_at DATETIME(6) NOT NULL COMMENT '记录最近更新时间（UTC，由应用在修改记录时刷新）',
    PRIMARY KEY (id),
    FOREIGN KEY(user_id) REFERENCES users (id),
    FOREIGN KEY(interview_id) REFERENCES interviews (id),
    FOREIGN KEY(turn_id) REFERENCES interview_turns (id)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='AI 调用的供应商、模型、用量、延迟、结果和成本记录' COLLATE utf8mb4_0900_bin;

CREATE INDEX ix_ai_call_logs_interview_id ON ai_call_logs (interview_id);

CREATE INDEX ix_ai_call_logs_user_id ON ai_call_logs (user_id);

CREATE TABLE interview_realtime_metrics (
    id VARCHAR(36) NOT NULL COMMENT '实时质量采样记录ID，UUID',
    created_at DATETIME(6) NOT NULL COMMENT '服务端接收采样时间，UTC',
    user_id BIGINT NOT NULL COMMENT '面试所属用户数字UID，关联users.id',
    interview_id VARCHAR(36) NOT NULL COMMENT '模拟面试流程ID，关联interviews.id',
    turn_id VARCHAR(36) COMMENT '关联正式问答轮次interview_turns.id；连接级事件可为空',
    sample_id VARCHAR(96) NOT NULL COMMENT '客户端稳定采样编号；同一用户重复上报此编号只记录一次',
    response_id VARCHAR(96) COMMENT '本次AI响应编号，用于区分已取消或迟到的音频与文本；可为空',
    client VARCHAR(16) NOT NULL COMMENT '采样来源：WEB=网页，WECHAT=微信小程序，SERVER=服务端',
    event VARCHAR(32) NOT NULL COMMENT '事件：TURN_SWITCH=回答结束到播放开始，MODEL_WAIT=模型等待，PLAYBACK_STALL=播放卡顿，RECONNECT=连接恢复，VIDEO_DEGRADED=录像降级，BOUNDARY_FEEDBACK=用户标注判停结果',
    duration_ms INTEGER COMMENT '该事件客户端测得的耗时，单位毫秒；无耗时信息时为空',
    outcome VARCHAR(16) NOT NULL COMMENT '事件结果：OK=成功，TIMEOUT=超时，ERROR=异常，CANCELLED=取消，INCORRECT=用户标注误判',
    PRIMARY KEY (id),
    CONSTRAINT uq_realtime_metric_owner_sample UNIQUE (user_id, sample_id),
    FOREIGN KEY(user_id) REFERENCES users (id),
    FOREIGN KEY(interview_id) REFERENCES interviews (id),
    FOREIGN KEY(turn_id) REFERENCES interview_turns (id)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='实时面试延迟与异常采样；客户端自报与真实样本标注分开统计，不保存原始音视频、回答文本或密钥' COLLATE utf8mb4_0900_bin;

CREATE INDEX ix_realtime_metric_interview ON interview_realtime_metrics (interview_id, turn_id);

CREATE INDEX ix_realtime_metric_window ON interview_realtime_metrics (created_at, client, event);

CREATE TABLE invitation_rewards (
    id VARCHAR(36) NOT NULL COMMENT '记录唯一标识（UUID）',
    created_at DATETIME(6) NOT NULL COMMENT '创建时间（UTC）',
    updated_at DATETIME(6) NOT NULL COMMENT '最后变更时间（UTC）',
    inviter_id BIGINT NOT NULL COMMENT '获得奖励的邀请人 ID；BIGINT数字编号，关联users.id',
    config_version INTEGER NOT NULL COMMENT '活动配置版本',
    milestone INTEGER NOT NULL COMMENT '已达到的第几个门槛，从 1 递增',
    usage_id VARCHAR(36) NOT NULL COMMENT '实际奖励权益流水 ID',
    PRIMARY KEY (id),
    CONSTRAINT uq_invitation_reward_milestone UNIQUE (inviter_id, config_version, milestone),
    FOREIGN KEY(inviter_id) REFERENCES users (id),
    FOREIGN KEY(usage_id) REFERENCES usage_ledger (id)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='邀请人每个配置版本的里程碑奖励，唯一键防止重复发放' COLLATE utf8mb4_0900_bin;

CREATE TABLE resume_assets (
    user_id BIGINT NOT NULL COMMENT '所属用户 ID，关联 users.id，用于数据归属校验；BIGINT数字编号，关联users.id',
    asset_id VARCHAR(36) NOT NULL COMMENT '简历原始文件资产 ID，关联 media_assets.id，一份文件对应一份解析记录',
    parse_status VARCHAR(24) NOT NULL COMMENT '简历解析状态：PENDING_UPLOAD=待上传，PROCESSING=处理中，READY=就绪，FAILED=失败，DELETED=已删除',
    text_encrypted LONGTEXT COMMENT '从 PDF/DOCX 提取的简历文字原文，采用加密存储',
    summary_encrypted LONGTEXT COMMENT '加密结构化简历 JSON，含教育、工作、项目、技能及原文证据',
    task_id VARCHAR(36) COMMENT '简历解析异步任务 ID，关联 outbox_events.id',
    id VARCHAR(36) NOT NULL COMMENT '记录唯一标识（UUID，由应用生成）',
    created_at DATETIME(6) NOT NULL COMMENT '记录创建时间（UTC，精确到微秒，由应用写入）',
    updated_at DATETIME(6) NOT NULL COMMENT '记录最近更新时间（UTC，由应用在修改记录时刷新）',
    PRIMARY KEY (id),
    FOREIGN KEY(user_id) REFERENCES users (id),
    UNIQUE (asset_id),
    FOREIGN KEY(asset_id) REFERENCES media_assets (id)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='简历文件关联、解析状态、加密原文和结构化简历摘要' COLLATE utf8mb4_0900_bin;

CREATE INDEX ix_resume_assets_user_id ON resume_assets (user_id);

CREATE TABLE usage_credit_allocations (
    id VARCHAR(36) NOT NULL COMMENT '权益流水分类明细 ID（UUID）',
    usage_id VARCHAR(36) NOT NULL COMMENT '权益流水 ID，关联 usage_ledger.id',
    mode VARCHAR(16) NOT NULL COMMENT '次数来源：TEXT/VOICE/VIDEO=对应类型；UNIVERSAL=历史通用次数',
    quantity INTEGER NOT NULL COMMENT '该类型次数变化，单位次；发放为正、预占或退款为负；释放按原来源返还',
    created_at DATETIME(6) NOT NULL COMMENT '创建时间（UTC）',
    updated_at DATETIME(6) NOT NULL COMMENT '最后变更时间（UTC）',
    PRIMARY KEY (id),
    CONSTRAINT uq_usage_credit_mode UNIQUE (usage_id, mode),
    FOREIGN KEY(usage_id) REFERENCES usage_ledger (id)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='权益流水的类型分配明细，保证取消、重试及退款使用原始类型；历史无明细流水视为通用次数' COLLATE utf8mb4_0900_bin;

CREATE TABLE user_accounts (
    id VARCHAR(36) NOT NULL COMMENT '记录唯一标识（UUID）',
    created_at DATETIME(6) NOT NULL COMMENT '创建时间（UTC）',
    updated_at DATETIME(6) NOT NULL COMMENT '最后变更时间（UTC）',
    user_id BIGINT NOT NULL COMMENT '用户 ID，关联 users.id；BIGINT数字编号，关联users.id',
    email_hash VARCHAR(64) COMMENT '规范化邮箱的 HMAC，唯一查找键；不保存明文邮箱',
    email_encrypted LONGTEXT COMMENT '加密的已验证邮箱地址',
    password_hash VARCHAR(256) COMMENT 'scrypt 密码散列，含随机盐；不保存明文密码',
    auth_version INTEGER NOT NULL COMMENT '用户会话版本；改密和换绑后递增，使旧令牌失效' DEFAULT '0',
    avatar_asset_id VARCHAR(36) COMMENT '已验证的头像媒体资产 ID',
    phone_encrypted LONGTEXT COMMENT '可选联系手机号（加密）；仅联系信息，未认证且不用于登录',
    system_avatar_key VARCHAR(16) COMMENT '用户选择的系统头像目录标识',
    login_phone_hash VARCHAR(64) COMMENT '已验证登录手机号的HMAC；唯一索引uq_account_login_phone，历史未验证联系号码不自动绑定',
    login_phone_encrypted LONGTEXT COMMENT '已验证登录手机号密文；独立于可选联系手机号，用于登录和短信安全操作',
    phone_verified_at DATETIME(6) COMMENT '当前登录手机号验证成功时间（UTC）；换绑更新，注销清空',
    PRIMARY KEY (id),
    UNIQUE (user_id),
    FOREIGN KEY(user_id) REFERENCES users (id),
    UNIQUE (email_hash),
    FOREIGN KEY(avatar_asset_id) REFERENCES media_assets (id)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='用户邮箱账号、安全凭证与资料扩展；关联既有业务用户' COLLATE utf8mb4_0900_bin;

CREATE UNIQUE INDEX uq_account_login_phone ON user_accounts (login_phone_hash);

ALTER TABLE interviews ADD CONSTRAINT fk_interview_resume FOREIGN KEY(resume_asset_id) REFERENCES resume_assets (id);

ALTER TABLE media_assets ADD CONSTRAINT fk_media_turn FOREIGN KEY(turn_id) REFERENCES interview_turns (id);

ALTER TABLE interview_turns ADD CONSTRAINT fk_turn_answer FOREIGN KEY(answer_asset_id) REFERENCES media_assets (id);

ALTER TABLE interview_turns ADD CONSTRAINT fk_turn_tts FOREIGN KEY(question_asset_id) REFERENCES media_assets (id);

INSERT INTO interview_companies (id, code, name, full_name, aliases_json, website_url, logo_url, industry, description, status, sort_order, created_at, updated_at) VALUES ('006467c4-fad6-57b5-8453-c497de0c2cdd', 'ALIBABA', '阿里巴巴', '阿里巴巴集团', '["阿里", "Alibaba"]', 'https://www.alibabagroup.com/', NULL, '电子商务与云计算', '公司资料与公开面经关联题目入口。', 'ACTIVE', 0, '2026-11-18 00:00:00', '2026-11-18 00:00:00');

INSERT INTO interview_companies (id, code, name, full_name, aliases_json, website_url, logo_url, industry, description, status, sort_order, created_at, updated_at) VALUES ('ffce7a87-dab4-5d94-a561-ebb50d9695ac', 'TENCENT', '腾讯', '腾讯', '["Tencent"]', 'https://www.tencent.com/zh-cn/', NULL, '互联网服务与科技', '公司资料与公开面经关联题目入口。', 'ACTIVE', 10, '2026-11-18 00:00:00', '2026-11-18 00:00:00');

INSERT INTO interview_companies (id, code, name, full_name, aliases_json, website_url, logo_url, industry, description, status, sort_order, created_at, updated_at) VALUES ('af73a35a-3835-5a4e-9ff9-70414fee97d5', 'BYTEDANCE', '字节跳动', '字节跳动', '["字节", "头条", "今日头条", "ByteDance"]', 'https://www.bytedance.com/', NULL, '互联网服务与科技', '公司资料与公开面经关联题目入口；头条为历史资料检索别名。', 'ACTIVE', 20, '2026-11-18 00:00:00', '2026-11-18 00:00:00');

INSERT INTO interview_companies (id, code, name, full_name, aliases_json, website_url, logo_url, industry, description, status, sort_order, created_at, updated_at) VALUES ('276c6af8-b64b-546a-8ace-57ba08a1fad9', 'BAIDU', '百度', '百度', '["Baidu"]', 'https://home.baidu.com/', NULL, '人工智能与互联网服务', '公司资料与公开面经关联题目入口。', 'ACTIVE', 30, '2026-11-18 00:00:00', '2026-11-18 00:00:00');

INSERT INTO interview_companies (id, code, name, full_name, aliases_json, website_url, logo_url, industry, description, status, sort_order, created_at, updated_at) VALUES ('dde9ac6c-ed98-5d10-b8a1-fd3546ddb7f5', 'JD', '京东', '京东集团', '["JD", "Jingdong"]', 'https://www.jd.com/', NULL, '零售与供应链科技', '公司资料与公开面经关联题目入口。', 'ACTIVE', 40, '2026-11-18 00:00:00', '2026-11-18 00:00:00');

INSERT INTO interview_companies (id, code, name, full_name, aliases_json, website_url, logo_url, industry, description, status, sort_order, created_at, updated_at) VALUES ('924f625a-0660-5280-9a1e-0118580c1021', 'HUAWEI', '华为', '华为', '["Huawei"]', 'https://www.huawei.com/cn/', NULL, '信息与通信技术', '公司资料与公开面经关联题目入口；OD等用工类型应以来源标注为准。', 'ACTIVE', 50, '2026-11-18 00:00:00', '2026-11-18 00:00:00');

INSERT INTO interview_companies (id, code, name, full_name, aliases_json, website_url, logo_url, industry, description, status, sort_order, created_at, updated_at) VALUES ('387511a9-7a39-53c0-a08c-c51732583f3a', 'MEITUAN', '美团', '美团', '["Meituan"]', 'https://www.meituan.com/', NULL, '生活服务与零售科技', '公司资料与公开面经关联题目入口。', 'ACTIVE', 60, '2026-11-18 00:00:00', '2026-11-18 00:00:00');

INSERT INTO interview_positions (id, code, name, family, description, status, sort_order, created_at, updated_at) VALUES ('7dec245e-91d0-5f74-8a12-db0379bda1d6', 'BACKEND_GENERAL', '通用后端开发', 'BACKEND', '不依赖特定编程语言的数据库、网络及分布式工程题', 'ACTIVE', 0, '2026-11-18 00:00:00', '2026-11-18 00:00:00');

INSERT INTO interview_positions (id, code, name, family, description, status, sort_order, created_at, updated_at) VALUES ('8dde78bf-424f-5074-9db7-cec505a44c4e', 'JAVA_BACKEND', 'Java 后端开发', 'BACKEND', 'Java/JVM/Spring及通用后端题', 'ACTIVE', 10, '2026-11-18 00:00:00', '2026-11-18 00:00:00');

INSERT INTO interview_positions (id, code, name, family, description, status, sort_order, created_at, updated_at) VALUES ('0e88af15-4e59-5aaa-84ef-558cf4d72734', 'PYTHON_BACKEND', 'Python 后端开发', 'BACKEND', 'Python/FastAPI/异步及通用后端题', 'ACTIVE', 20, '2026-11-18 00:00:00', '2026-11-18 00:00:00');

INSERT INTO interview_positions (id, code, name, family, description, status, sort_order, created_at, updated_at) VALUES ('f3fa9bba-ecc7-507a-81d5-540919153af6', 'GO_BACKEND', 'Go 后端开发', 'BACKEND', 'Go/并发及通用后端题', 'ACTIVE', 30, '2026-11-18 00:00:00', '2026-11-18 00:00:00');

INSERT INTO interview_positions (id, code, name, family, description, status, sort_order, created_at, updated_at) VALUES ('25059865-8a41-58c6-a2a4-2cddee554bc4', 'FRONTEND', '前端开发', 'FRONTEND', 'JavaScript/TypeScript/浏览器及前端框架', 'ACTIVE', 40, '2026-11-18 00:00:00', '2026-11-18 00:00:00');

INSERT INTO interview_positions (id, code, name, family, description, status, sort_order, created_at, updated_at) VALUES ('cbe28a09-6d23-5d8a-934e-389d00e0a2fe', 'TEST_ENGINEER', '测试工程师', 'TEST', '测试理论、自动化及质量保障', 'ACTIVE', 50, '2026-11-18 00:00:00', '2026-11-18 00:00:00');

INSERT INTO interview_positions (id, code, name, family, description, status, sort_order, created_at, updated_at) VALUES ('35eb4edf-3edf-5b61-b518-0c9cf33371ba', 'TEST_LEAD', '测试负责人', 'TEST', '测试架构、质量治理及团队管理', 'ACTIVE', 60, '2026-11-18 00:00:00', '2026-11-18 00:00:00');

INSERT INTO interview_positions (id, code, name, family, description, status, sort_order, created_at, updated_at) VALUES ('5c9b4112-90ed-5e5c-9b8b-4e4a209af670', 'AI_ALGORITHM', 'AI 算法工程师', 'AI', '机器学习、模型训练及算法评测', 'ACTIVE', 70, '2026-11-18 00:00:00', '2026-11-18 00:00:00');

INSERT INTO interview_positions (id, code, name, family, description, status, sort_order, created_at, updated_at) VALUES ('648ec5b0-f733-5032-a263-6fd8b76c7638', 'AI_APPLICATION', 'AI 应用工程师', 'AI', 'LLM/RAG/Agent及应用工程实践', 'ACTIVE', 80, '2026-11-18 00:00:00', '2026-11-18 00:00:00');

INSERT INTO interview_positions (id, code, name, family, description, status, sort_order, created_at, updated_at) VALUES ('df38f9b4-503f-5f1b-a715-8f5755730b3f', 'SRE', '运维 / SRE', 'SRE', '运维、可靠性、监控及基础设施', 'ACTIVE', 90, '2026-11-18 00:00:00', '2026-11-18 00:00:00');

INSERT INTO interview_positions (id, code, name, family, description, status, sort_order, created_at, updated_at) VALUES ('b970aef4-1e72-5951-a001-b3d3c5f2be82', 'CPP_ENGINEER', 'C / C++ 开发', 'CPP', 'C/C++、系统及内存管理', 'ACTIVE', 100, '2026-11-18 00:00:00', '2026-11-18 00:00:00');

INSERT INTO interview_positions (id, code, name, family, description, status, sort_order, created_at, updated_at) VALUES ('7e13e9d2-9fda-5221-8b66-e757a6e630ef', 'GENERAL', '通用沟通与项目经历', 'GENERAL', '跨岗位沟通、行为及项目经历题；不用于绕过技术题岗位过滤', 'ACTIVE', 110, '2026-11-18 00:00:00', '2026-11-18 00:00:00');

INSERT INTO question_practice_rules (id, created_at, updated_at, version, enabled, free_question_limit, interview_reward, max_rounds, vip_all_questions, voice_enabled) VALUES ('default', '2026-11-18 00:00:00', '2026-11-18 00:00:00', 1, true, 3, 1, 3, true, true);

INSERT INTO sms_channels (id, created_at, updated_at, enabled, assets) VALUES ('default', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, false, '{"signatures": [], "templates": []}');

INSERT INTO user_uid_sequences (name, next_uid) SELECT 'users', COALESCE(MAX(uid) + 1, 10000000) FROM users HAVING NOT EXISTS (SELECT 1 FROM user_uid_sequences WHERE name = 'users');

INSERT INTO alembic_version (version_num) VALUES ('t9de852ac43');
