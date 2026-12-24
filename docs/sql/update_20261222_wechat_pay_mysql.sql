-- 2026-12-22 微信支付：q6fa829ce15 -> r7bc630ea21。
-- 新增支付幂等上下文；无商户私钥、API v3密钥或用户业务数据。
-- 与Alembic upgrade head二选一；MySQL DDL隐式提交，执行前备份。
SET NAMES utf8mb4;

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
