-- 新主网已执行的套餐配置快照；按主网商品及管理员ID匹配。不要在本地重放。
SET NAMES utf8mb4;
START TRANSACTION;
UPDATE product_skus SET updated_at='2026-12-06 14:08:05.700310', status='PUBLISHED' WHERE product_skus.id = '3ff79b37-8514-4d1e-89ca-9239ce3d5e32' AND product_skus.status = 'DRAFT';
COMMIT;
