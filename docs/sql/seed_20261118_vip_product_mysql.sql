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
