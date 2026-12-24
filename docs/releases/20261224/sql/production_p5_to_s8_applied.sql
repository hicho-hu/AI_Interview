-- 主网已于2026-12-24执行成功，本文件仅供归档，请勿重复执行。
-- 适用升级路径：p5e9a718bd04 -> s8cd741fb32；无业务数据或密钥。
-- Running upgrade p5e9a718bd04 -> q6fa829ce15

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

ALTER TABLE sms_challenges ADD COLUMN context_hash VARCHAR(64) COMMENT '验证码验证场景HMAC；微信注册关联待注册凭证，普通Web验证码为空，禁止跨场景消费';

UPDATE alembic_version SET version_num='q6fa829ce15' WHERE alembic_version.version_num = 'p5e9a718bd04';

-- Running upgrade q6fa829ce15 -> r7bc630ea21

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

ALTER TABLE payment_channel_configs COMMENT '支付渠道配置元数据；微信Native及JSAPI配置加密保存，真实密钥仅保存在服务器环境或Secret文件';

UPDATE alembic_version SET version_num='r7bc630ea21' WHERE alembic_version.version_num = 'q6fa829ce15';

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
