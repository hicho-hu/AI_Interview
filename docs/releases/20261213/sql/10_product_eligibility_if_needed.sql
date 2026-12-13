-- 2026-12-06 新手礼包首单资格：m2b6d4e58a71 -> n3c7e5f69b82。
-- 商品新增仅限新用户标记及注册可购天数；默认7天，退款不恢复首单资格。
-- 补标历史T_3和启航类STARTER商品，不改价格、已付订单或用户余额。
-- 与Alembic upgrade head二选一；MySQL DDL隐式提交，执行前备份。
SET NAMES utf8mb4;

-- Running upgrade m2b6d4e58a71 -> n3c7e5f69b82

ALTER TABLE product_skus ADD COLUMN new_user_only BOOL NOT NULL COMMENT '是否仅限新用户首单：须在注册时限内且从未成功支付；退款不恢复资格' DEFAULT false;

ALTER TABLE product_skus ADD COLUMN new_user_window_days INTEGER NOT NULL COMMENT '新用户首单可购注册时限，单位24小时天数，1至365天；仅new_user_only为真时生效' DEFAULT '7';

UPDATE product_skus SET new_user_only=TRUE WHERE code='T_3' OR (code='STARTER' AND (name LIKE '%启航%' OR name LIKE '%新手%'));

UPDATE alembic_version SET version_num='n3c7e5f69b82' WHERE alembic_version.version_num = 'm2b6d4e58a71';
