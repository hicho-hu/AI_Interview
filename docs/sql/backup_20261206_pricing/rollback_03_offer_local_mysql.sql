-- 仅在未继续发布其他版本前回退；保留所有订单及已购权益，不删除历史商品。
-- 本地已执行的套餐配置快照；按本地商品及管理员ID匹配。主网请运行发布脚本，不直接重放此文件。
SET NAMES utf8mb4;
START TRANSACTION;
UPDATE product_skus SET updated_at='2026-12-06 13:31:43.338760', status='RETIRED' WHERE product_skus.id = '2965b872-3642-410e-8934-0ad5c7323709' AND product_skus.status = 'PUBLISHED';
UPDATE product_skus SET updated_at='2026-12-06 13:31:43.341757', status='PUBLISHED' WHERE product_skus.id = '9cd4acbd-1eb2-42a7-84fe-1a59cca6ccc0' AND product_skus.status = 'RETIRED';
COMMIT;
