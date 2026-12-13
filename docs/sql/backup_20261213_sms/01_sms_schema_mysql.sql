-- 2026-12-13 短信模板管理与手机号账号：n3c7e5f69b82 -> o4d8f607ac93。
-- 新增3个短信表及3个已验证手机号字段；历史联系号码不会自动成为登录身份。
-- 默认关闭短信，部署后由管台同步审核通过的模板并开启。
-- 与Alembic upgrade head二选一；不包含AccessKey、Secret或用户资料。
SET NAMES utf8mb4;

-- Running upgrade n3c7e5f69b82 -> o4d8f607ac93

ALTER TABLE user_accounts ADD COLUMN login_phone_hash VARCHAR(64) COMMENT '已验证登录手机号的HMAC；唯一索引uq_account_login_phone，历史未验证联系号码不自动绑定';

ALTER TABLE user_accounts ADD COLUMN login_phone_encrypted LONGTEXT COMMENT '已验证登录手机号密文；独立于可选联系手机号，用于登录和短信安全操作';

ALTER TABLE user_accounts ADD COLUMN phone_verified_at DATETIME(6) COMMENT '当前登录手机号验证成功时间（UTC）；换绑更新，注销清空';

CREATE UNIQUE INDEX uq_account_login_phone ON user_accounts (login_phone_hash);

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
    PRIMARY KEY (id),
    CONSTRAINT ck_sms_attempts CHECK (attempts BETWEEN 0 AND 5),
    UNIQUE (request_key_hash),
    FOREIGN KEY(user_id) REFERENCES users (id),
    FOREIGN KEY(config_id) REFERENCES sms_template_configs (id)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='持久化验证码挑战、发送幂等和尝试次数；明文验证码不落库，供应商超时不自动重发' COLLATE utf8mb4_0900_bin;

CREATE INDEX ix_sms_ip_created ON sms_challenges (ip_hash, created_at);

CREATE INDEX ix_sms_owner_created ON sms_challenges (user_id, created_at);

CREATE INDEX ix_sms_phone_created ON sms_challenges (phone_hash, created_at);

INSERT INTO sms_channels (id, created_at, updated_at, enabled, assets) VALUES ('default', CURRENT_TIMESTAMP, CURRENT_TIMESTAMP, false, '{"signatures": [], "templates": []}');

UPDATE alembic_version SET version_num='o4d8f607ac93' WHERE alembic_version.version_num = 'n3c7e5f69b82';
