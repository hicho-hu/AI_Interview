-- 仅下架本次新增的主网已发布商品；保留历史订单、管理员和邀请配置，新手草稿继续保留。
-- 新主网已执行的商品配置快照，使用主网商品/发布管理员ID；不含管理员凭证。勿在本地重放。
SET NAMES utf8mb4;
START TRANSACTION;
UPDATE product_skus SET updated_at='2026-12-06 14:01:56.698959', status='RETIRED' WHERE product_skus.id = '57a72204-20d4-4cf5-8db4-ee3d5409d8dc' AND product_skus.status = 'PUBLISHED';
UPDATE product_skus SET updated_at='2026-12-06 14:01:56.702244', status='RETIRED' WHERE product_skus.id = '85e8e64f-49bb-4188-a55a-5bdc26926363' AND product_skus.status = 'PUBLISHED';
UPDATE product_skus SET updated_at='2026-12-06 14:01:56.705369', status='RETIRED' WHERE product_skus.id = 'b41b0626-e69a-43c6-a4c3-0cbff4830c51' AND product_skus.status = 'PUBLISHED';
UPDATE product_skus SET updated_at='2026-12-06 14:01:56.709219', status='RETIRED' WHERE product_skus.id = 'fea38c27-6ab8-4a33-bf24-ffffc4eb9b6d' AND product_skus.status = 'PUBLISHED';
COMMIT;
