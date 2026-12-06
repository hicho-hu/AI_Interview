-- 仅在未继续发布其他版本前回退；保留所有订单及已购权益，不删除历史商品。
-- 本地已执行的套餐配置快照；按本地商品及管理员ID匹配。主网请运行发布脚本，不直接重放此文件。
SET NAMES utf8mb4;
START TRANSACTION;
UPDATE product_skus SET updated_at='2026-12-06 12:26:42.012884', status='RETIRED' WHERE product_skus.id = '141292f4-dbbf-4c6a-a648-d68d4bee5b28' AND product_skus.status = 'PUBLISHED';
UPDATE product_skus SET updated_at='2026-12-06 12:26:42.014980', status='RETIRED' WHERE product_skus.id = '262ea179-2638-4796-8ca9-1d5eeaa78053' AND product_skus.status = 'PUBLISHED';
UPDATE product_skus SET updated_at='2026-12-06 12:26:42.017963', status='RETIRED' WHERE product_skus.id = '3a528f18-c8e3-45fa-b368-12a8488d945d' AND product_skus.status = 'PUBLISHED';
UPDATE product_skus SET updated_at='2026-12-06 12:26:42.023646', status='RETIRED' WHERE product_skus.id = '9cd4acbd-1eb2-42a7-84fe-1a59cca6ccc0' AND product_skus.status = 'PUBLISHED';
UPDATE product_skus SET updated_at='2026-12-06 12:26:42.026181', status='RETIRED' WHERE product_skus.id = 'f3faff73-de87-4896-b133-68950ae85bbb' AND product_skus.status = 'PUBLISHED';
UPDATE product_skus SET updated_at='2026-12-06 12:26:42.026667', status='PUBLISHED' WHERE product_skus.id = '0b570ba4-86f3-4642-b7a7-c7709a0801ea' AND product_skus.status = 'RETIRED';
UPDATE product_skus SET updated_at='2026-12-06 12:26:42.027091', status='PUBLISHED' WHERE product_skus.id = '2efa2294-a4eb-4a51-8cd6-072ec097da11' AND product_skus.status = 'RETIRED';
UPDATE product_skus SET updated_at='2026-12-06 12:26:42.027556', status='PUBLISHED' WHERE product_skus.id = '3d84c69b-d5ef-4dfc-ad82-a7d54815d83c' AND product_skus.status = 'RETIRED';
UPDATE product_skus SET updated_at='2026-12-06 12:26:42.028207', status='PUBLISHED' WHERE product_skus.id = '65620a5b-0aa1-4f43-bfd5-bd8faafb5030' AND product_skus.status = 'RETIRED';
UPDATE product_skus SET updated_at='2026-12-06 12:26:42.028943', status='PUBLISHED' WHERE product_skus.id = '8088984b-240f-45dc-bb70-2f696b065201' AND product_skus.status = 'RETIRED';
UPDATE product_skus SET updated_at='2026-12-06 12:26:42.029388', status='PUBLISHED' WHERE product_skus.id = '81a10b5b-ce7e-4d33-bb3c-9fae0c7ecad1' AND product_skus.status = 'RETIRED';
UPDATE product_skus SET updated_at='2026-12-06 12:26:42.030016', status='PUBLISHED' WHERE product_skus.id = '9102688f-e312-40eb-bc29-89d83012a4ce' AND product_skus.status = 'RETIRED';
UPDATE product_skus SET updated_at='2026-12-06 12:26:42.030487', status='PUBLISHED' WHERE product_skus.id = 'b23fe5e6-5a8d-4a22-92d4-c02d1affe712' AND product_skus.status = 'RETIRED';
INSERT INTO invitation_configs (id, created_at, updated_at, version, enabled, threshold, inviter_rewards, invitee_rewards, created_by) VALUES ('e6d87e28-1f7a-461c-a7e3-08d74953db40', '2026-12-06 12:26:42.031837', '2026-12-06 12:26:42.031839', 4, true, 1, '{"TEXT": 3, "VIDEO": 1, "VOICE": 1}', '{"TEXT": 1, "VIDEO": 1, "VOICE": 1}', '15b69739-c230-4475-a5a5-e8e7df980912');
COMMIT;
