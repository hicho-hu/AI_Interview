-- 2026-12-15 微信身份与手机号统一账号：p5e9a718bd04 -> q6fa829ce15。
-- 新增微信身份及短期登录请求表，短信挑战增加场景HMAC；不导入或合并用户业务数据。
-- 新微信身份必须验证手机号后注册或关联已有手机号账号；注册奖励只发一次。
-- 与Alembic upgrade head二选一；MySQL DDL隐式提交，执行前备份。
SET NAMES utf8mb4;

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
