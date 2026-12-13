-- 2026-12-13 新增9.9元新手体验包；仅新增商品数据，不修改表结构、其他套餐、订单和已购权益。
-- 需要已部署新用户首单限制（n3c7e5f69b82及之后）并已有启用的超级管理员。
-- 单连接执行，遇错停止并ROLLBACK；不使用mysql --force。已有此SKU任何版本时跳过，避免覆盖管台运营配置。
SET NAMES utf8mb4;
START TRANSACTION;
SET @trial_admin_id = NULL;
SELECT id INTO @trial_admin_id FROM admin_users
WHERE `role`='SUPER_ADMIN' AND status='ACTIVE' ORDER BY created_at, id LIMIT 1 FOR UPDATE;
SET @trial_insert = (@trial_admin_id IS NOT NULL AND NOT EXISTS(SELECT 1 FROM product_skus WHERE code='STARTER_TRIAL'));
SET @trial_product_id = UUID();
SET @trial_now = UTC_TIMESTAMP(6);
INSERT INTO product_skus (
    id, created_at, updated_at, code, version, name, kind, amount_minor, original_minor,
    credits, validity_days, currency, description, status, created_by, published_at,
    interview_credits, vip_days, new_user_only, new_user_window_days
)
SELECT @trial_product_id, @trial_now, @trial_now, 'STARTER_TRIAL', 1,
       '新手体验包', 'PACK', 990, 990,
       3, 1, 'CNY', '仅注册7天内且从未成功支付的用户首单可购，与其他新手套餐共享首购资格，退款不恢复资格。含1天VIP及文字、语音、视频各1次。次数一次性到账、长期有效，不自动续费。', 'PUBLISHED',
       @trial_admin_id, @trial_now, JSON_OBJECT('TEXT', 1, 'VOICE', 1, 'VIDEO', 1), 1, 1, 7
WHERE @trial_insert;
SET @trial_created = ROW_COUNT();
INSERT INTO admin_audit_logs (
    id, created_at, updated_at, admin_id, action, resource_id, reason, result, ip, request_id
)
SELECT UUID(), @trial_now, @trial_now, @trial_admin_id, 'PRODUCT_PUBLISHED', @trial_product_id,
       '新增9.9元新手体验包：1天VIP及三种模拟面试各1次', 'SUCCESS', 'sql', 'starter-trial-20261213'
WHERE @trial_created=1;
COMMIT;
SELECT CASE WHEN @trial_admin_id IS NULL THEN 'MISSING_ACTIVE_SUPER_ADMIN'
            WHEN @trial_created=1 THEN 'CREATED' ELSE 'EXISTING_SKU_PRESERVED' END AS result,
       code, name, amount_minor, vip_days, interview_credits, new_user_only, new_user_window_days, status
FROM (SELECT 1) AS probe LEFT JOIN product_skus ON code='STARTER_TRIAL';
