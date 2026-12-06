-- 本地已执行的套餐配置快照；按本地商品及管理员ID匹配。主网请运行发布脚本，不直接重放此文件。
SET NAMES utf8mb4;
START TRANSACTION;
INSERT IGNORE INTO product_skus (id, created_at, updated_at, code, version, name, kind, amount_minor, original_minor, credits, validity_days, currency, description, status, created_by, published_at, interview_credits, vip_days, new_user_only, new_user_window_days) VALUES ('2965b872-3642-410e-8934-0ad5c7323709', '2026-12-06 13:31:43.256741', '2026-12-06 13:31:43.303732', 'STARTER', 2, '新手7天启航包', 'PACK', 1990, 1990, 3, 7, 'CNY', '仅注册7天内且从未成功支付的用户首单可购，退款不恢复资格。含7天VIP及文字、语音、视频各1次。次数一次性到账、长期有效，不自动续费。', 'PUBLISHED', '15b69739-c230-4475-a5a5-e8e7df980912', '2026-12-06 13:31:43.299799', '{"TEXT": 1, "VIDEO": 1, "VOICE": 1}', 7, true, 7);
UPDATE product_skus SET updated_at='2026-12-06 13:31:43.305180', status='RETIRED' WHERE product_skus.id = '9cd4acbd-1eb2-42a7-84fe-1a59cca6ccc0' AND product_skus.status = 'PUBLISHED';
COMMIT;
