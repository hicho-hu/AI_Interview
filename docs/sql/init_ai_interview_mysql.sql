-- AI 模拟面试服务：MySQL 8.4 首次启动基础数据
-- 先完成 ai_interview_mysql.sql 建表或 alembic upgrade head，再导入本文件。
-- 生成器：python -m scripts.export_initial_data_sql；使用方法见 docs/initial-data.md。
-- 共享模板不含凭证；首次导入前在同一连接设置 @bootstrap_admin_password_hash，
-- 并设置 @bootstrap_admin_mfa_secret_encrypted（未启用 MFA 时可为 NULL）。
-- 推荐导入生成器输出的 var/bootstrap/init_ai_interview_mysql.sql，已包含所需变量。
-- 生产 MFA 密文须由与应用相同的 SECRET_KEY / ENCRYPTION_KEY 生成。
-- 按登录名、SKU 编码和邀请配置是否存在补缺；不覆盖账号密码、角色、状态或运营配置。
-- 已存在同名账号须为 ACTIVE 的 SUPER_ADMIN，才能作为新增套餐与规则的创建者。
-- 单连接执行全部语句，遇错停止并 ROLLBACK；mysql 不要使用 --force。
-- 权限由 app/modules/admin/security.py 内置，GET /api/v1/admin/roles 直接读取；无需角色表。
-- 当前角色权限树（* 表示全部权限）：
-- SUPER_ADMIN（超级管理员）
--   └─ *
-- OPERATIONS（运营管理员）
--   └─ ai:read
--   └─ dashboard:read
--   └─ feedback:read
--   └─ feedback:write
--   └─ growth:read
--   └─ growth:write
--   └─ interview:read
--   └─ product:read
--   └─ product:write
--   └─ quality:assign
--   └─ quality:read
--   └─ question:read
--   └─ question:write
--   └─ sms:read
--   └─ sms:write
--   └─ user:read
-- SUPPORT（客服人员）
--   └─ dashboard:read
--   └─ entitlement:grant
--   └─ feedback:read
--   └─ feedback:write
--   └─ interview:read
--   └─ report:retry
--   └─ user:read
--   └─ user:update
-- QUALITY（质检专员）
--   └─ ai:read
--   └─ interview:content
--   └─ interview:read
--   └─ media:play
--   └─ quality:read
--   └─ quality:update
-- FINANCE（财务人员）
--   └─ finance:read
--   └─ growth:read
--   └─ growth:write
--   └─ order:refund
--   └─ payment:read
--   └─ payment:write
--   └─ product:read
--   └─ product:write
--   └─ reconciliation:write
-- AUDITOR（审计安全）
--   └─ audit:read
--   └─ feedback:read
--   └─ sms:read
--   └─ system:read

SET NAMES utf8mb4;

SET @bootstrap_admin_login = 'admin';

SET @bootstrap_admin_display_name = '超级管理员';

START TRANSACTION;

SET @bootstrap_now = UTC_TIMESTAMP(6);

-- 1. 初始超级管理员：使用应用相同的 scrypt 散列，不写明文密码。
INSERT INTO admin_users (
    id, created_at, updated_at, login_name, display_name, password_hash,
    `role`, status, mfa_secret_encrypted, last_mfa_step, last_login_at
)
SELECT UUID(), @bootstrap_now, @bootstrap_now, @bootstrap_admin_login,
       @bootstrap_admin_display_name, @bootstrap_admin_password_hash,
       'SUPER_ADMIN', 'ACTIVE', @bootstrap_admin_mfa_secret_encrypted, NULL, NULL
WHERE NOT EXISTS (
    SELECT 1 FROM admin_users WHERE login_name = @bootstrap_admin_login
);

SET @bootstrap_admin_created = ROW_COUNT();

SET @bootstrap_admin_id = (
    SELECT id FROM admin_users
    WHERE login_name = @bootstrap_admin_login AND `role` = 'SUPER_ADMIN' AND status = 'ACTIVE'
);

SET @bootstrap_products_created = 0;

-- 2. 6个默认套餐：售价单位为人民币分；同 SKU 已有任何版本时跳过，不重新上架。

INSERT INTO product_skus (
    id, created_at, updated_at, code, version, name, kind, amount_minor,
    original_minor, credits, validity_days, currency, description, status,
    created_by, published_at, interview_credits, vip_days, new_user_only, new_user_window_days
)
SELECT UUID(), @bootstrap_now, @bootstrap_now, 'SINGLE', 1,
       '单次补充包', 'SINGLE', 990,
       990, 1, 30, 'CNY',
       '1次通用模拟面试，可任选文字、语音或视频；次数一次性到账、长期有效；不含VIP。', 'PUBLISHED', @bootstrap_admin_id,
       @bootstrap_now, NULL, 0,
       0, 7
WHERE NOT EXISTS (
    SELECT 1 FROM product_skus WHERE code = 'SINGLE'
);

SET @bootstrap_products_created = @bootstrap_products_created + ROW_COUNT();

INSERT INTO product_skus (
    id, created_at, updated_at, code, version, name, kind, amount_minor,
    original_minor, credits, validity_days, currency, description, status,
    created_by, published_at, interview_credits, vip_days, new_user_only, new_user_window_days
)
SELECT UUID(), @bootstrap_now, @bootstrap_now, 'STARTER_TRIAL', 1,
       '新手体验包', 'PACK', 990,
       990, 3, 1, 'CNY',
       '仅注册7天内且从未成功支付的用户首单可购，与其他新手套餐共享首购资格，退款不恢复资格。含1天VIP及文字、语音、视频各1次。次数一次性到账、长期有效，不自动续费。', 'PUBLISHED', @bootstrap_admin_id,
       @bootstrap_now, JSON_OBJECT('TEXT', 1, 'VOICE', 1, 'VIDEO', 1), 1,
       1, 7
WHERE NOT EXISTS (
    SELECT 1 FROM product_skus WHERE code = 'STARTER_TRIAL'
);

SET @bootstrap_products_created = @bootstrap_products_created + ROW_COUNT();

INSERT INTO product_skus (
    id, created_at, updated_at, code, version, name, kind, amount_minor,
    original_minor, credits, validity_days, currency, description, status,
    created_by, published_at, interview_credits, vip_days, new_user_only, new_user_window_days
)
SELECT UUID(), @bootstrap_now, @bootstrap_now, 'STARTER', 1,
       '新手7天启航包', 'PACK', 1990,
       1990, 3, 7, 'CNY',
       '仅注册7天内且从未成功支付的用户首单可购，退款不恢复资格。含7天VIP及文字、语音、视频各1次。次数一次性到账、长期有效，不自动续费。', 'PUBLISHED', @bootstrap_admin_id,
       @bootstrap_now, JSON_OBJECT('TEXT', 1, 'VOICE', 1, 'VIDEO', 1), 7,
       1, 7
WHERE NOT EXISTS (
    SELECT 1 FROM product_skus WHERE code = 'STARTER'
);

SET @bootstrap_products_created = @bootstrap_products_created + ROW_COUNT();

INSERT INTO product_skus (
    id, created_at, updated_at, code, version, name, kind, amount_minor,
    original_minor, credits, validity_days, currency, description, status,
    created_by, published_at, interview_credits, vip_days, new_user_only, new_user_window_days
)
SELECT UUID(), @bootstrap_now, @bootstrap_now, 'PACK_10', 1,
       '30天求职冲刺包', 'MONTH', 5990,
       5990, 10, 30, 'CNY',
       '30天VIP全库真题实操，加10次模拟面试（文字4、语音4、视频2）。次数一次性到账、长期有效，不按月补发。可重复购买，不自动续费。', 'PUBLISHED', @bootstrap_admin_id,
       @bootstrap_now, JSON_OBJECT('TEXT', 4, 'VOICE', 4, 'VIDEO', 2), 30,
       0, 7
WHERE NOT EXISTS (
    SELECT 1 FROM product_skus WHERE code = 'PACK_10'
);

SET @bootstrap_products_created = @bootstrap_products_created + ROW_COUNT();

INSERT INTO product_skus (
    id, created_at, updated_at, code, version, name, kind, amount_minor,
    original_minor, credits, validity_days, currency, description, status,
    created_by, published_at, interview_credits, vip_days, new_user_only, new_user_window_days
)
SELECT UUID(), @bootstrap_now, @bootstrap_now, 'MONTHLY', 1,
       '90天求职进阶包', 'QUARTER', 12900,
       12900, 20, 90, 'CNY',
       '90天VIP全库真题实操，加20次模拟面试（文字8、语音8、视频4）。次数一次性到账、长期有效，不按月补发。可重复购买，不自动续费。', 'PUBLISHED', @bootstrap_admin_id,
       @bootstrap_now, JSON_OBJECT('TEXT', 8, 'VOICE', 8, 'VIDEO', 4), 90,
       0, 7
WHERE NOT EXISTS (
    SELECT 1 FROM product_skus WHERE code = 'MONTHLY'
);

SET @bootstrap_products_created = @bootstrap_products_created + ROW_COUNT();

INSERT INTO product_skus (
    id, created_at, updated_at, code, version, name, kind, amount_minor,
    original_minor, credits, validity_days, currency, description, status,
    created_by, published_at, interview_credits, vip_days, new_user_only, new_user_window_days
)
SELECT UUID(), @bootstrap_now, @bootstrap_now, 'VIP_MONTHLY', 1,
       '真题VIP月卡', 'MONTH', 2990,
       2990, 0, 30, 'CNY',
       '30天VIP，解锁全部已发布大厂真题、AI追问、复盘与讲解；不含模拟面试次数。不自动续费。', 'PUBLISHED', @bootstrap_admin_id,
       @bootstrap_now, JSON_OBJECT('TEXT', 0, 'VOICE', 0, 'VIDEO', 0), 30,
       0, 7
WHERE NOT EXISTS (
    SELECT 1 FROM product_skus WHERE code = 'VIP_MONTHLY'
);

SET @bootstrap_products_created = @bootstrap_products_created + ROW_COUNT();

-- 3. 邀请活动：每邀请 1 名有效新用户，邀请人得 1 次文字面试；新人另得 1 次。
-- 已有任意配置版本时跳过，避免覆盖现行活动或改变其版本归因。
INSERT INTO invitation_configs (
    id, created_at, updated_at, version, enabled, threshold,
    inviter_rewards, invitee_rewards, created_by
)
SELECT UUID(), @bootstrap_now, @bootstrap_now, 1, TRUE, 1,
       JSON_OBJECT('TEXT', 1, 'VOICE', 0, 'VIDEO', 0), JSON_OBJECT('TEXT', 1, 'VOICE', 0, 'VIDEO', 0),
       @bootstrap_admin_id
WHERE NOT EXISTS (SELECT 1 FROM invitation_configs);

SET @bootstrap_invitation_created = ROW_COUNT();

-- 4. 有新增数据时追加初始化审计；不记录密码散列、动态码或 MFA 密钥。
INSERT INTO admin_audit_logs (
    id, created_at, updated_at, admin_id, action, resource_id, reason,
    result, ip, request_id
)
SELECT UUID(), @bootstrap_now, @bootstrap_now, @bootstrap_admin_id,
       'SYSTEM_BOOTSTRAP', 'system:first-start', '首次启动初始化管理员、权益套餐和邀请配置',
       'SUCCESS', 'local', 'bootstrap-sql-v1'
WHERE @bootstrap_admin_created + @bootstrap_products_created + @bootstrap_invitation_created > 0;

COMMIT;

-- 查看实际创建数量；重复导入应全部为 0。生成的密码仅在账号首次插入时生效。
SELECT @bootstrap_admin_id AS admin_id,
       @bootstrap_admin_login AS login_name,
       @bootstrap_admin_created AS admins_created,
       @bootstrap_products_created AS products_created,
       @bootstrap_invitation_created AS invitation_configs_created;

SET @bootstrap_admin_password_hash = NULL;

SET @bootstrap_admin_mfa_secret_encrypted = NULL;
