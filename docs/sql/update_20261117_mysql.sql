-- AI面试官：2026-11-17 数据库变更汇总（MySQL 8.4 / InnoDB / utf8mb4）
--
-- 本文件由今天新增的三段 Alembic 迁移离线导出，按版本顺序合并。
-- 完整升级路径：e913c5ab7d20 -> f5a9d2c71304 -> g6b0e3d82415 -> h7c1e9f03526。
--
-- 变更记录：
-- 1. f5a9d2c71304：users 新增 BIGINT uid 和唯一索引 ux_users_uid；
--    新增 user_uid_sequences，历史用户按 created_at、id 排序从 10000000 补齐编号。
-- 2. g6b0e3d82415：users.id 及 20 处用户关联字段改为 BIGINT；
--    新增 user_id_aliases 保留旧 UUID 映射；CHECK 约束保证 users.id = users.uid；
--    同步转换引用用户的审计资源标识、任务聚合标识、权益幂等键和后台幂等作用域；
--    迁移前捕获外键名称及删除/更新规则，转换完成后恢复。
--    20 处用户关联字段：
--    audit_logs.user_id、email_challenges.user_id、idempotency_records.user_id、
--    interview_credit_balances.user_id、invitation_codes.user_id、job_profiles.user_id、
--    orders.user_id、outbox_events.user_id、referral_registrations.invitee_id、
--    referral_registrations.inviter_id、user_consents.user_id、interviews.user_id、
--    promotion_attributions.user_id、feedback.user_id、media_assets.user_id、
--    usage_ledger.user_id、ai_call_logs.user_id、invitation_rewards.inviter_id、
--    resume_assets.user_id、user_accounts.user_id。
-- 3. h7c1e9f03526：新增 question_sources、question_items、question_crawl_runs；
--    包含来源及商用许可、SHA-256 唯一约束、岗位/技能/公司/知识点标签、
--    难度/经验范围、审核状态、参考答案与评分标准、采集游标及任务计数。
--
-- 简历管理和解析优化、面试时间适配、视频展示、产品名称等应用变更没有新增 DDL。
-- 题库管理角色权限在应用代码中定义，初始化 SQL 的变更只有权限说明注释，
-- 无需向已有库重新导入初始化数据。本文件不包含管理员账号、密钥或真实业务数据。
--
-- 执行前检查：SELECT DATABASE(); SELECT version_num FROM alembic_version;
-- 根据当前版本选择执行范围：
--   e913c5ab7d20：执行完整文件。
--   f5a9d2c71304：从“第二段”开始执行，包含后续校验。
--   g6b0e3d82415：从“第三段”开始执行，包含后续校验。
--   h7c1e9f03526：已经完成全部变更，无需执行。
--   其他版本：先用 Alembic 升级到匹配版本，不直接执行本文件。
--
-- 本文件是已有库增量升级 SQL，只执行一次，不是全新建库脚本。
-- 请先备份目标库，并停止 API / Worker / Beat，完成后配合新代码重启服务。
-- MySQL DDL 会隐式提交，不能依赖事务整体回滚；执行失败应停止并核对版本和表结构。
-- 必须在同一数据库连接中依次执行，保留外键恢复所需的会话变量和 PREPARE。
-- 与 alembic upgrade head 选择一种方式，不重复执行；不要使用 mysql --force。
-- 执行示例（将数据库名替换为目标库）：
-- mysql --default-character-set=utf8mb4 -h 127.0.0.1 -u root -p AI_Interview < docs/sql/update_20261117_mysql.sql
--
SET NAMES utf8mb4;
SET time_zone = '+00:00';

-- ============================================================================
-- 第一段：分配从 10000000 开始递增的用户 UID
-- 执行前版本：e913c5ab7d20；执行后版本：f5a9d2c71304
-- ============================================================================
-- Running upgrade e913c5ab7d20 -> f5a9d2c71304

CREATE TABLE user_uid_sequences (
    name VARCHAR(32) NOT NULL COMMENT '编号序列名称；users=公开用户UID序列',
    next_uid BIGINT NOT NULL COMMENT '下一次分配的公开用户UID，初始10000000；与用户创建在同一事务中递增',
    PRIMARY KEY (name)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='公开用户UID分配序列；数据库行锁保证多进程并发注册不重复，不依赖Redis' COLLATE utf8mb4_0900_bin;

ALTER TABLE users ADD COLUMN uid BIGINT COMMENT '公开用户编号：从10000000开始按分配顺序递增，唯一且不复用；内部关联仍使用users.id';

UPDATE users AS u INNER JOIN (SELECT id, 9999999 + ROW_NUMBER() OVER (ORDER BY created_at, id) AS assigned_uid FROM users) AS numbered ON u.id = numbered.id SET u.uid = numbered.assigned_uid WHERE u.uid IS NULL;

INSERT INTO user_uid_sequences (name, next_uid) SELECT 'users', COALESCE(MAX(uid) + 1, 10000000) FROM users HAVING NOT EXISTS (SELECT 1 FROM user_uid_sequences WHERE name = 'users');

ALTER TABLE users MODIFY uid BIGINT NOT NULL COMMENT '公开用户编号：从10000000开始按分配顺序递增，唯一且不复用；内部关联仍使用users.id';

CREATE UNIQUE INDEX ux_users_uid ON users (uid);

UPDATE alembic_version SET version_num='f5a9d2c71304' WHERE alembic_version.version_num = 'e913c5ab7d20';

-- ============================================================================
-- 第二段：用户主键和 20 处用户外键改为 BIGINT
-- 执行前版本：f5a9d2c71304；执行后版本：g6b0e3d82415
-- ============================================================================
-- Running upgrade f5a9d2c71304 -> g6b0e3d82415

CREATE TABLE user_id_aliases (
    legacy_id VARCHAR(36) NOT NULL COMMENT '迁移前用户标识（UUID）；仅兼容旧令牌、链接及文件路径，不再作为业务主键',
    user_id BIGINT NOT NULL COMMENT '现行数字用户主键，关联users.id；每个旧标识仅对应一个用户',
    PRIMARY KEY (legacy_id),
    UNIQUE (user_id)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='用户旧标识兼容映射；业务主键及外键已统一为BIGINT数字编号' COLLATE utf8mb4_0900_bin;

INSERT INTO user_id_aliases (legacy_id, user_id) SELECT id, uid FROM users WHERE id<>CAST(uid AS CHAR);

SET @uid_drop_0 = COALESCE((SELECT CONCAT('ALTER TABLE `audit_logs` DROP FOREIGN KEY `', REPLACE(k.CONSTRAINT_NAME, '`', '``'), '`') FROM information_schema.KEY_COLUMN_USAGE k WHERE k.TABLE_SCHEMA=DATABASE() AND k.TABLE_NAME='audit_logs' AND k.COLUMN_NAME='user_id' AND k.REFERENCED_TABLE_NAME='users' AND k.REFERENCED_COLUMN_NAME='id' LIMIT 1), 'DO 0');

SET @uid_restore_0 = COALESCE((SELECT CONCAT('ALTER TABLE `audit_logs` ADD CONSTRAINT `', REPLACE(k.CONSTRAINT_NAME, '`', '``'), '` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE ', r.DELETE_RULE, ' ON UPDATE ', r.UPDATE_RULE) FROM information_schema.KEY_COLUMN_USAGE k JOIN information_schema.REFERENTIAL_CONSTRAINTS r ON r.CONSTRAINT_SCHEMA=k.CONSTRAINT_SCHEMA AND r.CONSTRAINT_NAME=k.CONSTRAINT_NAME AND r.TABLE_NAME=k.TABLE_NAME WHERE k.TABLE_SCHEMA=DATABASE() AND k.TABLE_NAME='audit_logs' AND k.COLUMN_NAME='user_id' AND k.REFERENCED_TABLE_NAME='users' AND k.REFERENCED_COLUMN_NAME='id' LIMIT 1), 'ALTER TABLE `audit_logs` ADD CONSTRAINT `fk_audit_logs_user_id_users` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`)');

SET @uid_drop_1 = COALESCE((SELECT CONCAT('ALTER TABLE `email_challenges` DROP FOREIGN KEY `', REPLACE(k.CONSTRAINT_NAME, '`', '``'), '`') FROM information_schema.KEY_COLUMN_USAGE k WHERE k.TABLE_SCHEMA=DATABASE() AND k.TABLE_NAME='email_challenges' AND k.COLUMN_NAME='user_id' AND k.REFERENCED_TABLE_NAME='users' AND k.REFERENCED_COLUMN_NAME='id' LIMIT 1), 'DO 0');

SET @uid_restore_1 = COALESCE((SELECT CONCAT('ALTER TABLE `email_challenges` ADD CONSTRAINT `', REPLACE(k.CONSTRAINT_NAME, '`', '``'), '` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE ', r.DELETE_RULE, ' ON UPDATE ', r.UPDATE_RULE) FROM information_schema.KEY_COLUMN_USAGE k JOIN information_schema.REFERENTIAL_CONSTRAINTS r ON r.CONSTRAINT_SCHEMA=k.CONSTRAINT_SCHEMA AND r.CONSTRAINT_NAME=k.CONSTRAINT_NAME AND r.TABLE_NAME=k.TABLE_NAME WHERE k.TABLE_SCHEMA=DATABASE() AND k.TABLE_NAME='email_challenges' AND k.COLUMN_NAME='user_id' AND k.REFERENCED_TABLE_NAME='users' AND k.REFERENCED_COLUMN_NAME='id' LIMIT 1), 'ALTER TABLE `email_challenges` ADD CONSTRAINT `fk_email_challenges_user_id_users` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`)');

SET @uid_drop_2 = COALESCE((SELECT CONCAT('ALTER TABLE `idempotency_records` DROP FOREIGN KEY `', REPLACE(k.CONSTRAINT_NAME, '`', '``'), '`') FROM information_schema.KEY_COLUMN_USAGE k WHERE k.TABLE_SCHEMA=DATABASE() AND k.TABLE_NAME='idempotency_records' AND k.COLUMN_NAME='user_id' AND k.REFERENCED_TABLE_NAME='users' AND k.REFERENCED_COLUMN_NAME='id' LIMIT 1), 'DO 0');

SET @uid_restore_2 = COALESCE((SELECT CONCAT('ALTER TABLE `idempotency_records` ADD CONSTRAINT `', REPLACE(k.CONSTRAINT_NAME, '`', '``'), '` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE ', r.DELETE_RULE, ' ON UPDATE ', r.UPDATE_RULE) FROM information_schema.KEY_COLUMN_USAGE k JOIN information_schema.REFERENTIAL_CONSTRAINTS r ON r.CONSTRAINT_SCHEMA=k.CONSTRAINT_SCHEMA AND r.CONSTRAINT_NAME=k.CONSTRAINT_NAME AND r.TABLE_NAME=k.TABLE_NAME WHERE k.TABLE_SCHEMA=DATABASE() AND k.TABLE_NAME='idempotency_records' AND k.COLUMN_NAME='user_id' AND k.REFERENCED_TABLE_NAME='users' AND k.REFERENCED_COLUMN_NAME='id' LIMIT 1), 'ALTER TABLE `idempotency_records` ADD CONSTRAINT `fk_idempotency_records_user_id_users` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`)');

SET @uid_drop_3 = COALESCE((SELECT CONCAT('ALTER TABLE `interview_credit_balances` DROP FOREIGN KEY `', REPLACE(k.CONSTRAINT_NAME, '`', '``'), '`') FROM information_schema.KEY_COLUMN_USAGE k WHERE k.TABLE_SCHEMA=DATABASE() AND k.TABLE_NAME='interview_credit_balances' AND k.COLUMN_NAME='user_id' AND k.REFERENCED_TABLE_NAME='users' AND k.REFERENCED_COLUMN_NAME='id' LIMIT 1), 'DO 0');

SET @uid_restore_3 = COALESCE((SELECT CONCAT('ALTER TABLE `interview_credit_balances` ADD CONSTRAINT `', REPLACE(k.CONSTRAINT_NAME, '`', '``'), '` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE ', r.DELETE_RULE, ' ON UPDATE ', r.UPDATE_RULE) FROM information_schema.KEY_COLUMN_USAGE k JOIN information_schema.REFERENTIAL_CONSTRAINTS r ON r.CONSTRAINT_SCHEMA=k.CONSTRAINT_SCHEMA AND r.CONSTRAINT_NAME=k.CONSTRAINT_NAME AND r.TABLE_NAME=k.TABLE_NAME WHERE k.TABLE_SCHEMA=DATABASE() AND k.TABLE_NAME='interview_credit_balances' AND k.COLUMN_NAME='user_id' AND k.REFERENCED_TABLE_NAME='users' AND k.REFERENCED_COLUMN_NAME='id' LIMIT 1), 'ALTER TABLE `interview_credit_balances` ADD CONSTRAINT `fk_interview_credit_balances_user_id_users` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`)');

SET @uid_drop_4 = COALESCE((SELECT CONCAT('ALTER TABLE `invitation_codes` DROP FOREIGN KEY `', REPLACE(k.CONSTRAINT_NAME, '`', '``'), '`') FROM information_schema.KEY_COLUMN_USAGE k WHERE k.TABLE_SCHEMA=DATABASE() AND k.TABLE_NAME='invitation_codes' AND k.COLUMN_NAME='user_id' AND k.REFERENCED_TABLE_NAME='users' AND k.REFERENCED_COLUMN_NAME='id' LIMIT 1), 'DO 0');

SET @uid_restore_4 = COALESCE((SELECT CONCAT('ALTER TABLE `invitation_codes` ADD CONSTRAINT `', REPLACE(k.CONSTRAINT_NAME, '`', '``'), '` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE ', r.DELETE_RULE, ' ON UPDATE ', r.UPDATE_RULE) FROM information_schema.KEY_COLUMN_USAGE k JOIN information_schema.REFERENTIAL_CONSTRAINTS r ON r.CONSTRAINT_SCHEMA=k.CONSTRAINT_SCHEMA AND r.CONSTRAINT_NAME=k.CONSTRAINT_NAME AND r.TABLE_NAME=k.TABLE_NAME WHERE k.TABLE_SCHEMA=DATABASE() AND k.TABLE_NAME='invitation_codes' AND k.COLUMN_NAME='user_id' AND k.REFERENCED_TABLE_NAME='users' AND k.REFERENCED_COLUMN_NAME='id' LIMIT 1), 'ALTER TABLE `invitation_codes` ADD CONSTRAINT `fk_invitation_codes_user_id_users` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`)');

SET @uid_drop_5 = COALESCE((SELECT CONCAT('ALTER TABLE `job_profiles` DROP FOREIGN KEY `', REPLACE(k.CONSTRAINT_NAME, '`', '``'), '`') FROM information_schema.KEY_COLUMN_USAGE k WHERE k.TABLE_SCHEMA=DATABASE() AND k.TABLE_NAME='job_profiles' AND k.COLUMN_NAME='user_id' AND k.REFERENCED_TABLE_NAME='users' AND k.REFERENCED_COLUMN_NAME='id' LIMIT 1), 'DO 0');

SET @uid_restore_5 = COALESCE((SELECT CONCAT('ALTER TABLE `job_profiles` ADD CONSTRAINT `', REPLACE(k.CONSTRAINT_NAME, '`', '``'), '` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE ', r.DELETE_RULE, ' ON UPDATE ', r.UPDATE_RULE) FROM information_schema.KEY_COLUMN_USAGE k JOIN information_schema.REFERENTIAL_CONSTRAINTS r ON r.CONSTRAINT_SCHEMA=k.CONSTRAINT_SCHEMA AND r.CONSTRAINT_NAME=k.CONSTRAINT_NAME AND r.TABLE_NAME=k.TABLE_NAME WHERE k.TABLE_SCHEMA=DATABASE() AND k.TABLE_NAME='job_profiles' AND k.COLUMN_NAME='user_id' AND k.REFERENCED_TABLE_NAME='users' AND k.REFERENCED_COLUMN_NAME='id' LIMIT 1), 'ALTER TABLE `job_profiles` ADD CONSTRAINT `fk_job_profiles_user_id_users` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`)');

SET @uid_drop_6 = COALESCE((SELECT CONCAT('ALTER TABLE `orders` DROP FOREIGN KEY `', REPLACE(k.CONSTRAINT_NAME, '`', '``'), '`') FROM information_schema.KEY_COLUMN_USAGE k WHERE k.TABLE_SCHEMA=DATABASE() AND k.TABLE_NAME='orders' AND k.COLUMN_NAME='user_id' AND k.REFERENCED_TABLE_NAME='users' AND k.REFERENCED_COLUMN_NAME='id' LIMIT 1), 'DO 0');

SET @uid_restore_6 = COALESCE((SELECT CONCAT('ALTER TABLE `orders` ADD CONSTRAINT `', REPLACE(k.CONSTRAINT_NAME, '`', '``'), '` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE ', r.DELETE_RULE, ' ON UPDATE ', r.UPDATE_RULE) FROM information_schema.KEY_COLUMN_USAGE k JOIN information_schema.REFERENTIAL_CONSTRAINTS r ON r.CONSTRAINT_SCHEMA=k.CONSTRAINT_SCHEMA AND r.CONSTRAINT_NAME=k.CONSTRAINT_NAME AND r.TABLE_NAME=k.TABLE_NAME WHERE k.TABLE_SCHEMA=DATABASE() AND k.TABLE_NAME='orders' AND k.COLUMN_NAME='user_id' AND k.REFERENCED_TABLE_NAME='users' AND k.REFERENCED_COLUMN_NAME='id' LIMIT 1), 'ALTER TABLE `orders` ADD CONSTRAINT `fk_orders_user_id_users` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`)');

SET @uid_drop_7 = COALESCE((SELECT CONCAT('ALTER TABLE `outbox_events` DROP FOREIGN KEY `', REPLACE(k.CONSTRAINT_NAME, '`', '``'), '`') FROM information_schema.KEY_COLUMN_USAGE k WHERE k.TABLE_SCHEMA=DATABASE() AND k.TABLE_NAME='outbox_events' AND k.COLUMN_NAME='user_id' AND k.REFERENCED_TABLE_NAME='users' AND k.REFERENCED_COLUMN_NAME='id' LIMIT 1), 'DO 0');

SET @uid_restore_7 = COALESCE((SELECT CONCAT('ALTER TABLE `outbox_events` ADD CONSTRAINT `', REPLACE(k.CONSTRAINT_NAME, '`', '``'), '` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE ', r.DELETE_RULE, ' ON UPDATE ', r.UPDATE_RULE) FROM information_schema.KEY_COLUMN_USAGE k JOIN information_schema.REFERENTIAL_CONSTRAINTS r ON r.CONSTRAINT_SCHEMA=k.CONSTRAINT_SCHEMA AND r.CONSTRAINT_NAME=k.CONSTRAINT_NAME AND r.TABLE_NAME=k.TABLE_NAME WHERE k.TABLE_SCHEMA=DATABASE() AND k.TABLE_NAME='outbox_events' AND k.COLUMN_NAME='user_id' AND k.REFERENCED_TABLE_NAME='users' AND k.REFERENCED_COLUMN_NAME='id' LIMIT 1), 'ALTER TABLE `outbox_events` ADD CONSTRAINT `fk_outbox_events_user_id_users` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`)');

SET @uid_drop_8 = COALESCE((SELECT CONCAT('ALTER TABLE `referral_registrations` DROP FOREIGN KEY `', REPLACE(k.CONSTRAINT_NAME, '`', '``'), '`') FROM information_schema.KEY_COLUMN_USAGE k WHERE k.TABLE_SCHEMA=DATABASE() AND k.TABLE_NAME='referral_registrations' AND k.COLUMN_NAME='invitee_id' AND k.REFERENCED_TABLE_NAME='users' AND k.REFERENCED_COLUMN_NAME='id' LIMIT 1), 'DO 0');

SET @uid_restore_8 = COALESCE((SELECT CONCAT('ALTER TABLE `referral_registrations` ADD CONSTRAINT `', REPLACE(k.CONSTRAINT_NAME, '`', '``'), '` FOREIGN KEY (`invitee_id`) REFERENCES `users` (`id`) ON DELETE ', r.DELETE_RULE, ' ON UPDATE ', r.UPDATE_RULE) FROM information_schema.KEY_COLUMN_USAGE k JOIN information_schema.REFERENTIAL_CONSTRAINTS r ON r.CONSTRAINT_SCHEMA=k.CONSTRAINT_SCHEMA AND r.CONSTRAINT_NAME=k.CONSTRAINT_NAME AND r.TABLE_NAME=k.TABLE_NAME WHERE k.TABLE_SCHEMA=DATABASE() AND k.TABLE_NAME='referral_registrations' AND k.COLUMN_NAME='invitee_id' AND k.REFERENCED_TABLE_NAME='users' AND k.REFERENCED_COLUMN_NAME='id' LIMIT 1), 'ALTER TABLE `referral_registrations` ADD CONSTRAINT `fk_referral_registrations_invitee_id_users` FOREIGN KEY (`invitee_id`) REFERENCES `users` (`id`)');

SET @uid_drop_9 = COALESCE((SELECT CONCAT('ALTER TABLE `referral_registrations` DROP FOREIGN KEY `', REPLACE(k.CONSTRAINT_NAME, '`', '``'), '`') FROM information_schema.KEY_COLUMN_USAGE k WHERE k.TABLE_SCHEMA=DATABASE() AND k.TABLE_NAME='referral_registrations' AND k.COLUMN_NAME='inviter_id' AND k.REFERENCED_TABLE_NAME='users' AND k.REFERENCED_COLUMN_NAME='id' LIMIT 1), 'DO 0');

SET @uid_restore_9 = COALESCE((SELECT CONCAT('ALTER TABLE `referral_registrations` ADD CONSTRAINT `', REPLACE(k.CONSTRAINT_NAME, '`', '``'), '` FOREIGN KEY (`inviter_id`) REFERENCES `users` (`id`) ON DELETE ', r.DELETE_RULE, ' ON UPDATE ', r.UPDATE_RULE) FROM information_schema.KEY_COLUMN_USAGE k JOIN information_schema.REFERENTIAL_CONSTRAINTS r ON r.CONSTRAINT_SCHEMA=k.CONSTRAINT_SCHEMA AND r.CONSTRAINT_NAME=k.CONSTRAINT_NAME AND r.TABLE_NAME=k.TABLE_NAME WHERE k.TABLE_SCHEMA=DATABASE() AND k.TABLE_NAME='referral_registrations' AND k.COLUMN_NAME='inviter_id' AND k.REFERENCED_TABLE_NAME='users' AND k.REFERENCED_COLUMN_NAME='id' LIMIT 1), 'ALTER TABLE `referral_registrations` ADD CONSTRAINT `fk_referral_registrations_inviter_id_users` FOREIGN KEY (`inviter_id`) REFERENCES `users` (`id`)');

SET @uid_drop_10 = COALESCE((SELECT CONCAT('ALTER TABLE `user_consents` DROP FOREIGN KEY `', REPLACE(k.CONSTRAINT_NAME, '`', '``'), '`') FROM information_schema.KEY_COLUMN_USAGE k WHERE k.TABLE_SCHEMA=DATABASE() AND k.TABLE_NAME='user_consents' AND k.COLUMN_NAME='user_id' AND k.REFERENCED_TABLE_NAME='users' AND k.REFERENCED_COLUMN_NAME='id' LIMIT 1), 'DO 0');

SET @uid_restore_10 = COALESCE((SELECT CONCAT('ALTER TABLE `user_consents` ADD CONSTRAINT `', REPLACE(k.CONSTRAINT_NAME, '`', '``'), '` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE ', r.DELETE_RULE, ' ON UPDATE ', r.UPDATE_RULE) FROM information_schema.KEY_COLUMN_USAGE k JOIN information_schema.REFERENTIAL_CONSTRAINTS r ON r.CONSTRAINT_SCHEMA=k.CONSTRAINT_SCHEMA AND r.CONSTRAINT_NAME=k.CONSTRAINT_NAME AND r.TABLE_NAME=k.TABLE_NAME WHERE k.TABLE_SCHEMA=DATABASE() AND k.TABLE_NAME='user_consents' AND k.COLUMN_NAME='user_id' AND k.REFERENCED_TABLE_NAME='users' AND k.REFERENCED_COLUMN_NAME='id' LIMIT 1), 'ALTER TABLE `user_consents` ADD CONSTRAINT `fk_user_consents_user_id_users` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`)');

SET @uid_drop_11 = COALESCE((SELECT CONCAT('ALTER TABLE `interviews` DROP FOREIGN KEY `', REPLACE(k.CONSTRAINT_NAME, '`', '``'), '`') FROM information_schema.KEY_COLUMN_USAGE k WHERE k.TABLE_SCHEMA=DATABASE() AND k.TABLE_NAME='interviews' AND k.COLUMN_NAME='user_id' AND k.REFERENCED_TABLE_NAME='users' AND k.REFERENCED_COLUMN_NAME='id' LIMIT 1), 'DO 0');

SET @uid_restore_11 = COALESCE((SELECT CONCAT('ALTER TABLE `interviews` ADD CONSTRAINT `', REPLACE(k.CONSTRAINT_NAME, '`', '``'), '` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE ', r.DELETE_RULE, ' ON UPDATE ', r.UPDATE_RULE) FROM information_schema.KEY_COLUMN_USAGE k JOIN information_schema.REFERENTIAL_CONSTRAINTS r ON r.CONSTRAINT_SCHEMA=k.CONSTRAINT_SCHEMA AND r.CONSTRAINT_NAME=k.CONSTRAINT_NAME AND r.TABLE_NAME=k.TABLE_NAME WHERE k.TABLE_SCHEMA=DATABASE() AND k.TABLE_NAME='interviews' AND k.COLUMN_NAME='user_id' AND k.REFERENCED_TABLE_NAME='users' AND k.REFERENCED_COLUMN_NAME='id' LIMIT 1), 'ALTER TABLE `interviews` ADD CONSTRAINT `fk_interviews_user_id_users` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`)');

SET @uid_drop_12 = COALESCE((SELECT CONCAT('ALTER TABLE `promotion_attributions` DROP FOREIGN KEY `', REPLACE(k.CONSTRAINT_NAME, '`', '``'), '`') FROM information_schema.KEY_COLUMN_USAGE k WHERE k.TABLE_SCHEMA=DATABASE() AND k.TABLE_NAME='promotion_attributions' AND k.COLUMN_NAME='user_id' AND k.REFERENCED_TABLE_NAME='users' AND k.REFERENCED_COLUMN_NAME='id' LIMIT 1), 'DO 0');

SET @uid_restore_12 = COALESCE((SELECT CONCAT('ALTER TABLE `promotion_attributions` ADD CONSTRAINT `', REPLACE(k.CONSTRAINT_NAME, '`', '``'), '` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE ', r.DELETE_RULE, ' ON UPDATE ', r.UPDATE_RULE) FROM information_schema.KEY_COLUMN_USAGE k JOIN information_schema.REFERENTIAL_CONSTRAINTS r ON r.CONSTRAINT_SCHEMA=k.CONSTRAINT_SCHEMA AND r.CONSTRAINT_NAME=k.CONSTRAINT_NAME AND r.TABLE_NAME=k.TABLE_NAME WHERE k.TABLE_SCHEMA=DATABASE() AND k.TABLE_NAME='promotion_attributions' AND k.COLUMN_NAME='user_id' AND k.REFERENCED_TABLE_NAME='users' AND k.REFERENCED_COLUMN_NAME='id' LIMIT 1), 'ALTER TABLE `promotion_attributions` ADD CONSTRAINT `fk_promotion_attributions_user_id_users` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`)');

SET @uid_drop_13 = COALESCE((SELECT CONCAT('ALTER TABLE `feedback` DROP FOREIGN KEY `', REPLACE(k.CONSTRAINT_NAME, '`', '``'), '`') FROM information_schema.KEY_COLUMN_USAGE k WHERE k.TABLE_SCHEMA=DATABASE() AND k.TABLE_NAME='feedback' AND k.COLUMN_NAME='user_id' AND k.REFERENCED_TABLE_NAME='users' AND k.REFERENCED_COLUMN_NAME='id' LIMIT 1), 'DO 0');

SET @uid_restore_13 = COALESCE((SELECT CONCAT('ALTER TABLE `feedback` ADD CONSTRAINT `', REPLACE(k.CONSTRAINT_NAME, '`', '``'), '` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE ', r.DELETE_RULE, ' ON UPDATE ', r.UPDATE_RULE) FROM information_schema.KEY_COLUMN_USAGE k JOIN information_schema.REFERENTIAL_CONSTRAINTS r ON r.CONSTRAINT_SCHEMA=k.CONSTRAINT_SCHEMA AND r.CONSTRAINT_NAME=k.CONSTRAINT_NAME AND r.TABLE_NAME=k.TABLE_NAME WHERE k.TABLE_SCHEMA=DATABASE() AND k.TABLE_NAME='feedback' AND k.COLUMN_NAME='user_id' AND k.REFERENCED_TABLE_NAME='users' AND k.REFERENCED_COLUMN_NAME='id' LIMIT 1), 'ALTER TABLE `feedback` ADD CONSTRAINT `fk_feedback_user_id_users` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`)');

SET @uid_drop_14 = COALESCE((SELECT CONCAT('ALTER TABLE `media_assets` DROP FOREIGN KEY `', REPLACE(k.CONSTRAINT_NAME, '`', '``'), '`') FROM information_schema.KEY_COLUMN_USAGE k WHERE k.TABLE_SCHEMA=DATABASE() AND k.TABLE_NAME='media_assets' AND k.COLUMN_NAME='user_id' AND k.REFERENCED_TABLE_NAME='users' AND k.REFERENCED_COLUMN_NAME='id' LIMIT 1), 'DO 0');

SET @uid_restore_14 = COALESCE((SELECT CONCAT('ALTER TABLE `media_assets` ADD CONSTRAINT `', REPLACE(k.CONSTRAINT_NAME, '`', '``'), '` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE ', r.DELETE_RULE, ' ON UPDATE ', r.UPDATE_RULE) FROM information_schema.KEY_COLUMN_USAGE k JOIN information_schema.REFERENTIAL_CONSTRAINTS r ON r.CONSTRAINT_SCHEMA=k.CONSTRAINT_SCHEMA AND r.CONSTRAINT_NAME=k.CONSTRAINT_NAME AND r.TABLE_NAME=k.TABLE_NAME WHERE k.TABLE_SCHEMA=DATABASE() AND k.TABLE_NAME='media_assets' AND k.COLUMN_NAME='user_id' AND k.REFERENCED_TABLE_NAME='users' AND k.REFERENCED_COLUMN_NAME='id' LIMIT 1), 'ALTER TABLE `media_assets` ADD CONSTRAINT `fk_media_assets_user_id_users` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`)');

SET @uid_drop_15 = COALESCE((SELECT CONCAT('ALTER TABLE `usage_ledger` DROP FOREIGN KEY `', REPLACE(k.CONSTRAINT_NAME, '`', '``'), '`') FROM information_schema.KEY_COLUMN_USAGE k WHERE k.TABLE_SCHEMA=DATABASE() AND k.TABLE_NAME='usage_ledger' AND k.COLUMN_NAME='user_id' AND k.REFERENCED_TABLE_NAME='users' AND k.REFERENCED_COLUMN_NAME='id' LIMIT 1), 'DO 0');

SET @uid_restore_15 = COALESCE((SELECT CONCAT('ALTER TABLE `usage_ledger` ADD CONSTRAINT `', REPLACE(k.CONSTRAINT_NAME, '`', '``'), '` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE ', r.DELETE_RULE, ' ON UPDATE ', r.UPDATE_RULE) FROM information_schema.KEY_COLUMN_USAGE k JOIN information_schema.REFERENTIAL_CONSTRAINTS r ON r.CONSTRAINT_SCHEMA=k.CONSTRAINT_SCHEMA AND r.CONSTRAINT_NAME=k.CONSTRAINT_NAME AND r.TABLE_NAME=k.TABLE_NAME WHERE k.TABLE_SCHEMA=DATABASE() AND k.TABLE_NAME='usage_ledger' AND k.COLUMN_NAME='user_id' AND k.REFERENCED_TABLE_NAME='users' AND k.REFERENCED_COLUMN_NAME='id' LIMIT 1), 'ALTER TABLE `usage_ledger` ADD CONSTRAINT `fk_usage_ledger_user_id_users` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`)');

SET @uid_drop_16 = COALESCE((SELECT CONCAT('ALTER TABLE `ai_call_logs` DROP FOREIGN KEY `', REPLACE(k.CONSTRAINT_NAME, '`', '``'), '`') FROM information_schema.KEY_COLUMN_USAGE k WHERE k.TABLE_SCHEMA=DATABASE() AND k.TABLE_NAME='ai_call_logs' AND k.COLUMN_NAME='user_id' AND k.REFERENCED_TABLE_NAME='users' AND k.REFERENCED_COLUMN_NAME='id' LIMIT 1), 'DO 0');

SET @uid_restore_16 = COALESCE((SELECT CONCAT('ALTER TABLE `ai_call_logs` ADD CONSTRAINT `', REPLACE(k.CONSTRAINT_NAME, '`', '``'), '` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE ', r.DELETE_RULE, ' ON UPDATE ', r.UPDATE_RULE) FROM information_schema.KEY_COLUMN_USAGE k JOIN information_schema.REFERENTIAL_CONSTRAINTS r ON r.CONSTRAINT_SCHEMA=k.CONSTRAINT_SCHEMA AND r.CONSTRAINT_NAME=k.CONSTRAINT_NAME AND r.TABLE_NAME=k.TABLE_NAME WHERE k.TABLE_SCHEMA=DATABASE() AND k.TABLE_NAME='ai_call_logs' AND k.COLUMN_NAME='user_id' AND k.REFERENCED_TABLE_NAME='users' AND k.REFERENCED_COLUMN_NAME='id' LIMIT 1), 'ALTER TABLE `ai_call_logs` ADD CONSTRAINT `fk_ai_call_logs_user_id_users` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`)');

SET @uid_drop_17 = COALESCE((SELECT CONCAT('ALTER TABLE `invitation_rewards` DROP FOREIGN KEY `', REPLACE(k.CONSTRAINT_NAME, '`', '``'), '`') FROM information_schema.KEY_COLUMN_USAGE k WHERE k.TABLE_SCHEMA=DATABASE() AND k.TABLE_NAME='invitation_rewards' AND k.COLUMN_NAME='inviter_id' AND k.REFERENCED_TABLE_NAME='users' AND k.REFERENCED_COLUMN_NAME='id' LIMIT 1), 'DO 0');

SET @uid_restore_17 = COALESCE((SELECT CONCAT('ALTER TABLE `invitation_rewards` ADD CONSTRAINT `', REPLACE(k.CONSTRAINT_NAME, '`', '``'), '` FOREIGN KEY (`inviter_id`) REFERENCES `users` (`id`) ON DELETE ', r.DELETE_RULE, ' ON UPDATE ', r.UPDATE_RULE) FROM information_schema.KEY_COLUMN_USAGE k JOIN information_schema.REFERENTIAL_CONSTRAINTS r ON r.CONSTRAINT_SCHEMA=k.CONSTRAINT_SCHEMA AND r.CONSTRAINT_NAME=k.CONSTRAINT_NAME AND r.TABLE_NAME=k.TABLE_NAME WHERE k.TABLE_SCHEMA=DATABASE() AND k.TABLE_NAME='invitation_rewards' AND k.COLUMN_NAME='inviter_id' AND k.REFERENCED_TABLE_NAME='users' AND k.REFERENCED_COLUMN_NAME='id' LIMIT 1), 'ALTER TABLE `invitation_rewards` ADD CONSTRAINT `fk_invitation_rewards_inviter_id_users` FOREIGN KEY (`inviter_id`) REFERENCES `users` (`id`)');

SET @uid_drop_18 = COALESCE((SELECT CONCAT('ALTER TABLE `resume_assets` DROP FOREIGN KEY `', REPLACE(k.CONSTRAINT_NAME, '`', '``'), '`') FROM information_schema.KEY_COLUMN_USAGE k WHERE k.TABLE_SCHEMA=DATABASE() AND k.TABLE_NAME='resume_assets' AND k.COLUMN_NAME='user_id' AND k.REFERENCED_TABLE_NAME='users' AND k.REFERENCED_COLUMN_NAME='id' LIMIT 1), 'DO 0');

SET @uid_restore_18 = COALESCE((SELECT CONCAT('ALTER TABLE `resume_assets` ADD CONSTRAINT `', REPLACE(k.CONSTRAINT_NAME, '`', '``'), '` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE ', r.DELETE_RULE, ' ON UPDATE ', r.UPDATE_RULE) FROM information_schema.KEY_COLUMN_USAGE k JOIN information_schema.REFERENTIAL_CONSTRAINTS r ON r.CONSTRAINT_SCHEMA=k.CONSTRAINT_SCHEMA AND r.CONSTRAINT_NAME=k.CONSTRAINT_NAME AND r.TABLE_NAME=k.TABLE_NAME WHERE k.TABLE_SCHEMA=DATABASE() AND k.TABLE_NAME='resume_assets' AND k.COLUMN_NAME='user_id' AND k.REFERENCED_TABLE_NAME='users' AND k.REFERENCED_COLUMN_NAME='id' LIMIT 1), 'ALTER TABLE `resume_assets` ADD CONSTRAINT `fk_resume_assets_user_id_users` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`)');

SET @uid_drop_19 = COALESCE((SELECT CONCAT('ALTER TABLE `user_accounts` DROP FOREIGN KEY `', REPLACE(k.CONSTRAINT_NAME, '`', '``'), '`') FROM information_schema.KEY_COLUMN_USAGE k WHERE k.TABLE_SCHEMA=DATABASE() AND k.TABLE_NAME='user_accounts' AND k.COLUMN_NAME='user_id' AND k.REFERENCED_TABLE_NAME='users' AND k.REFERENCED_COLUMN_NAME='id' LIMIT 1), 'DO 0');

SET @uid_restore_19 = COALESCE((SELECT CONCAT('ALTER TABLE `user_accounts` ADD CONSTRAINT `', REPLACE(k.CONSTRAINT_NAME, '`', '``'), '` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE ', r.DELETE_RULE, ' ON UPDATE ', r.UPDATE_RULE) FROM information_schema.KEY_COLUMN_USAGE k JOIN information_schema.REFERENTIAL_CONSTRAINTS r ON r.CONSTRAINT_SCHEMA=k.CONSTRAINT_SCHEMA AND r.CONSTRAINT_NAME=k.CONSTRAINT_NAME AND r.TABLE_NAME=k.TABLE_NAME WHERE k.TABLE_SCHEMA=DATABASE() AND k.TABLE_NAME='user_accounts' AND k.COLUMN_NAME='user_id' AND k.REFERENCED_TABLE_NAME='users' AND k.REFERENCED_COLUMN_NAME='id' LIMIT 1), 'ALTER TABLE `user_accounts` ADD CONSTRAINT `fk_user_accounts_user_id_users` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`)');

PREPARE uid_fk_change FROM @uid_drop_0;

EXECUTE uid_fk_change;

DEALLOCATE PREPARE uid_fk_change;

PREPARE uid_fk_change FROM @uid_drop_1;

EXECUTE uid_fk_change;

DEALLOCATE PREPARE uid_fk_change;

PREPARE uid_fk_change FROM @uid_drop_2;

EXECUTE uid_fk_change;

DEALLOCATE PREPARE uid_fk_change;

PREPARE uid_fk_change FROM @uid_drop_3;

EXECUTE uid_fk_change;

DEALLOCATE PREPARE uid_fk_change;

PREPARE uid_fk_change FROM @uid_drop_4;

EXECUTE uid_fk_change;

DEALLOCATE PREPARE uid_fk_change;

PREPARE uid_fk_change FROM @uid_drop_5;

EXECUTE uid_fk_change;

DEALLOCATE PREPARE uid_fk_change;

PREPARE uid_fk_change FROM @uid_drop_6;

EXECUTE uid_fk_change;

DEALLOCATE PREPARE uid_fk_change;

PREPARE uid_fk_change FROM @uid_drop_7;

EXECUTE uid_fk_change;

DEALLOCATE PREPARE uid_fk_change;

PREPARE uid_fk_change FROM @uid_drop_8;

EXECUTE uid_fk_change;

DEALLOCATE PREPARE uid_fk_change;

PREPARE uid_fk_change FROM @uid_drop_9;

EXECUTE uid_fk_change;

DEALLOCATE PREPARE uid_fk_change;

PREPARE uid_fk_change FROM @uid_drop_10;

EXECUTE uid_fk_change;

DEALLOCATE PREPARE uid_fk_change;

PREPARE uid_fk_change FROM @uid_drop_11;

EXECUTE uid_fk_change;

DEALLOCATE PREPARE uid_fk_change;

PREPARE uid_fk_change FROM @uid_drop_12;

EXECUTE uid_fk_change;

DEALLOCATE PREPARE uid_fk_change;

PREPARE uid_fk_change FROM @uid_drop_13;

EXECUTE uid_fk_change;

DEALLOCATE PREPARE uid_fk_change;

PREPARE uid_fk_change FROM @uid_drop_14;

EXECUTE uid_fk_change;

DEALLOCATE PREPARE uid_fk_change;

PREPARE uid_fk_change FROM @uid_drop_15;

EXECUTE uid_fk_change;

DEALLOCATE PREPARE uid_fk_change;

PREPARE uid_fk_change FROM @uid_drop_16;

EXECUTE uid_fk_change;

DEALLOCATE PREPARE uid_fk_change;

PREPARE uid_fk_change FROM @uid_drop_17;

EXECUTE uid_fk_change;

DEALLOCATE PREPARE uid_fk_change;

PREPARE uid_fk_change FROM @uid_drop_18;

EXECUTE uid_fk_change;

DEALLOCATE PREPARE uid_fk_change;

PREPARE uid_fk_change FROM @uid_drop_19;

EXECUTE uid_fk_change;

DEALLOCATE PREPARE uid_fk_change;

UPDATE `audit_logs` t JOIN user_id_aliases a ON t.`user_id`=a.legacy_id SET t.`user_id`=CAST(a.user_id AS CHAR);

UPDATE `email_challenges` t JOIN user_id_aliases a ON t.`user_id`=a.legacy_id SET t.`user_id`=CAST(a.user_id AS CHAR);

UPDATE `idempotency_records` t JOIN user_id_aliases a ON t.`user_id`=a.legacy_id SET t.`user_id`=CAST(a.user_id AS CHAR);

UPDATE `interview_credit_balances` t JOIN user_id_aliases a ON t.`user_id`=a.legacy_id SET t.`user_id`=CAST(a.user_id AS CHAR);

UPDATE `invitation_codes` t JOIN user_id_aliases a ON t.`user_id`=a.legacy_id SET t.`user_id`=CAST(a.user_id AS CHAR);

UPDATE `job_profiles` t JOIN user_id_aliases a ON t.`user_id`=a.legacy_id SET t.`user_id`=CAST(a.user_id AS CHAR);

UPDATE `orders` t JOIN user_id_aliases a ON t.`user_id`=a.legacy_id SET t.`user_id`=CAST(a.user_id AS CHAR);

UPDATE `outbox_events` t JOIN user_id_aliases a ON t.`user_id`=a.legacy_id SET t.`user_id`=CAST(a.user_id AS CHAR);

UPDATE `referral_registrations` t JOIN user_id_aliases a ON t.`invitee_id`=a.legacy_id SET t.`invitee_id`=CAST(a.user_id AS CHAR);

UPDATE `referral_registrations` t JOIN user_id_aliases a ON t.`inviter_id`=a.legacy_id SET t.`inviter_id`=CAST(a.user_id AS CHAR);

UPDATE `user_consents` t JOIN user_id_aliases a ON t.`user_id`=a.legacy_id SET t.`user_id`=CAST(a.user_id AS CHAR);

UPDATE `interviews` t JOIN user_id_aliases a ON t.`user_id`=a.legacy_id SET t.`user_id`=CAST(a.user_id AS CHAR);

UPDATE `promotion_attributions` t JOIN user_id_aliases a ON t.`user_id`=a.legacy_id SET t.`user_id`=CAST(a.user_id AS CHAR);

UPDATE `feedback` t JOIN user_id_aliases a ON t.`user_id`=a.legacy_id SET t.`user_id`=CAST(a.user_id AS CHAR);

UPDATE `media_assets` t JOIN user_id_aliases a ON t.`user_id`=a.legacy_id SET t.`user_id`=CAST(a.user_id AS CHAR);

UPDATE `usage_ledger` t JOIN user_id_aliases a ON t.`user_id`=a.legacy_id SET t.`user_id`=CAST(a.user_id AS CHAR);

UPDATE `ai_call_logs` t JOIN user_id_aliases a ON t.`user_id`=a.legacy_id SET t.`user_id`=CAST(a.user_id AS CHAR);

UPDATE `invitation_rewards` t JOIN user_id_aliases a ON t.`inviter_id`=a.legacy_id SET t.`inviter_id`=CAST(a.user_id AS CHAR);

UPDATE `resume_assets` t JOIN user_id_aliases a ON t.`user_id`=a.legacy_id SET t.`user_id`=CAST(a.user_id AS CHAR);

UPDATE `user_accounts` t JOIN user_id_aliases a ON t.`user_id`=a.legacy_id SET t.`user_id`=CAST(a.user_id AS CHAR);

UPDATE `audit_logs` t JOIN user_id_aliases a ON t.`resource_id`=a.legacy_id SET t.`resource_id`=CAST(a.user_id AS CHAR);

UPDATE `admin_audit_logs` t JOIN user_id_aliases a ON t.`resource_id`=a.legacy_id SET t.`resource_id`=CAST(a.user_id AS CHAR);

UPDATE `admin_approval_requests` t JOIN user_id_aliases a ON t.`resource_id`=a.legacy_id SET t.`resource_id`=CAST(a.user_id AS CHAR);

UPDATE `outbox_events` t JOIN user_id_aliases a ON t.`aggregate_id`=a.legacy_id SET t.`aggregate_id`=CAST(a.user_id AS CHAR);

UPDATE `usage_ledger` t JOIN user_id_aliases a ON t.`idempotency_key`=CONCAT('welcome:', a.legacy_id) SET t.`idempotency_key`=CONCAT('welcome:', CAST(a.user_id AS CHAR));

UPDATE `usage_ledger` t JOIN user_id_aliases a ON t.`idempotency_key`=CONCAT('invitee:', a.legacy_id) SET t.`idempotency_key`=CONCAT('invitee:', CAST(a.user_id AS CHAR));

UPDATE `usage_ledger` t JOIN user_id_aliases a ON t.`idempotency_key` LIKE CONCAT(CONCAT('inviter:', a.legacy_id), ':%') SET t.`idempotency_key`=CONCAT(CONCAT('inviter:', CAST(a.user_id AS CHAR)), SUBSTR(t.`idempotency_key`, LENGTH(CONCAT('inviter:', a.legacy_id)) + 1));

UPDATE `admin_idempotency_records` t JOIN user_id_aliases a ON t.`scope`=CONCAT('user:status:', a.legacy_id) SET t.`scope`=CONCAT('user:status:', CAST(a.user_id AS CHAR));

UPDATE `admin_idempotency_records` t JOIN user_id_aliases a ON t.`scope`=CONCAT('user:grant:direct:', a.legacy_id) SET t.`scope`=CONCAT('user:grant:direct:', CAST(a.user_id AS CHAR));

UPDATE `users` t JOIN user_id_aliases a ON t.`id`=a.legacy_id SET t.`id`=CAST(a.user_id AS CHAR);

ALTER TABLE audit_logs MODIFY user_id BIGINT NOT NULL COMMENT '所属用户 ID，关联 users.id，用于数据归属校验；BIGINT数字编号，关联users.id';

ALTER TABLE email_challenges MODIFY user_id BIGINT NULL COMMENT '绑定邮箱的操作用户 ID；注册或找回密码时为空；BIGINT数字编号，关联users.id';

ALTER TABLE idempotency_records MODIFY user_id BIGINT NOT NULL COMMENT '所属用户 ID，关联 users.id，用于数据归属校验；BIGINT数字编号，关联users.id';

ALTER TABLE interview_credit_balances MODIFY user_id BIGINT NOT NULL COMMENT '权益所属用户 ID，关联 users.id；BIGINT数字编号，关联users.id';

ALTER TABLE invitation_codes MODIFY user_id BIGINT NOT NULL COMMENT '邀请人用户 ID；BIGINT数字编号，关联users.id';

ALTER TABLE job_profiles MODIFY user_id BIGINT NOT NULL COMMENT '所属用户 ID，关联 users.id，用于数据归属校验；BIGINT数字编号，关联users.id';

ALTER TABLE orders MODIFY user_id BIGINT NOT NULL COMMENT '所属用户 ID，关联 users.id，用于数据归属校验；BIGINT数字编号，关联users.id';

ALTER TABLE outbox_events MODIFY user_id BIGINT NOT NULL COMMENT '所属用户 ID，关联 users.id，用于数据归属校验；BIGINT数字编号，关联users.id';

ALTER TABLE referral_registrations MODIFY invitee_id BIGINT NOT NULL COMMENT '验证邮箱并成功注册的受邀用户 ID；BIGINT数字编号，关联users.id';

ALTER TABLE referral_registrations MODIFY inviter_id BIGINT NOT NULL COMMENT '邀请人用户 ID；BIGINT数字编号，关联users.id';

ALTER TABLE user_consents MODIFY user_id BIGINT NOT NULL COMMENT '所属用户 ID，关联 users.id，用于数据归属校验；BIGINT数字编号，关联users.id';

ALTER TABLE interviews MODIFY user_id BIGINT NOT NULL COMMENT '所属用户 ID，关联 users.id，用于数据归属校验；BIGINT数字编号，关联users.id';

ALTER TABLE promotion_attributions MODIFY user_id BIGINT NOT NULL COMMENT '被推广注册的用户 ID；BIGINT数字编号，关联users.id';

ALTER TABLE feedback MODIFY user_id BIGINT NOT NULL COMMENT '所属用户 ID，关联 users.id，用于数据归属校验；BIGINT数字编号，关联users.id';

ALTER TABLE media_assets MODIFY user_id BIGINT NOT NULL COMMENT '所属用户 ID，关联 users.id，用于数据归属校验；BIGINT数字编号，关联users.id';

ALTER TABLE usage_ledger MODIFY user_id BIGINT NOT NULL COMMENT '所属用户 ID，关联 users.id，用于数据归属校验；BIGINT数字编号，关联users.id';

ALTER TABLE ai_call_logs MODIFY user_id BIGINT NOT NULL COMMENT '所属用户 ID，关联 users.id，用于数据归属校验；BIGINT数字编号，关联users.id';

ALTER TABLE invitation_rewards MODIFY inviter_id BIGINT NOT NULL COMMENT '获得奖励的邀请人 ID；BIGINT数字编号，关联users.id';

ALTER TABLE resume_assets MODIFY user_id BIGINT NOT NULL COMMENT '所属用户 ID，关联 users.id，用于数据归属校验；BIGINT数字编号，关联users.id';

ALTER TABLE user_accounts MODIFY user_id BIGINT NOT NULL COMMENT '用户 ID，关联 users.id；BIGINT数字编号，关联users.id';

ALTER TABLE users MODIFY id BIGINT NOT NULL COMMENT '用户数字主键：从10000000开始递增，与users.uid一致；关联业务表的用户归属';

ALTER TABLE users MODIFY uid BIGINT NOT NULL COMMENT '用户数字编号：与users.id相同，从10000000开始递增，唯一且不复用';

ALTER TABLE users ADD CONSTRAINT ck_users_id_matches_uid CHECK (id = uid);

PREPARE uid_fk_change FROM @uid_restore_0;

EXECUTE uid_fk_change;

DEALLOCATE PREPARE uid_fk_change;

PREPARE uid_fk_change FROM @uid_restore_1;

EXECUTE uid_fk_change;

DEALLOCATE PREPARE uid_fk_change;

PREPARE uid_fk_change FROM @uid_restore_2;

EXECUTE uid_fk_change;

DEALLOCATE PREPARE uid_fk_change;

PREPARE uid_fk_change FROM @uid_restore_3;

EXECUTE uid_fk_change;

DEALLOCATE PREPARE uid_fk_change;

PREPARE uid_fk_change FROM @uid_restore_4;

EXECUTE uid_fk_change;

DEALLOCATE PREPARE uid_fk_change;

PREPARE uid_fk_change FROM @uid_restore_5;

EXECUTE uid_fk_change;

DEALLOCATE PREPARE uid_fk_change;

PREPARE uid_fk_change FROM @uid_restore_6;

EXECUTE uid_fk_change;

DEALLOCATE PREPARE uid_fk_change;

PREPARE uid_fk_change FROM @uid_restore_7;

EXECUTE uid_fk_change;

DEALLOCATE PREPARE uid_fk_change;

PREPARE uid_fk_change FROM @uid_restore_8;

EXECUTE uid_fk_change;

DEALLOCATE PREPARE uid_fk_change;

PREPARE uid_fk_change FROM @uid_restore_9;

EXECUTE uid_fk_change;

DEALLOCATE PREPARE uid_fk_change;

PREPARE uid_fk_change FROM @uid_restore_10;

EXECUTE uid_fk_change;

DEALLOCATE PREPARE uid_fk_change;

PREPARE uid_fk_change FROM @uid_restore_11;

EXECUTE uid_fk_change;

DEALLOCATE PREPARE uid_fk_change;

PREPARE uid_fk_change FROM @uid_restore_12;

EXECUTE uid_fk_change;

DEALLOCATE PREPARE uid_fk_change;

PREPARE uid_fk_change FROM @uid_restore_13;

EXECUTE uid_fk_change;

DEALLOCATE PREPARE uid_fk_change;

PREPARE uid_fk_change FROM @uid_restore_14;

EXECUTE uid_fk_change;

DEALLOCATE PREPARE uid_fk_change;

PREPARE uid_fk_change FROM @uid_restore_15;

EXECUTE uid_fk_change;

DEALLOCATE PREPARE uid_fk_change;

PREPARE uid_fk_change FROM @uid_restore_16;

EXECUTE uid_fk_change;

DEALLOCATE PREPARE uid_fk_change;

PREPARE uid_fk_change FROM @uid_restore_17;

EXECUTE uid_fk_change;

DEALLOCATE PREPARE uid_fk_change;

PREPARE uid_fk_change FROM @uid_restore_18;

EXECUTE uid_fk_change;

DEALLOCATE PREPARE uid_fk_change;

PREPARE uid_fk_change FROM @uid_restore_19;

EXECUTE uid_fk_change;

DEALLOCATE PREPARE uid_fk_change;

ALTER TABLE user_id_aliases ADD CONSTRAINT fk_user_id_aliases_user_id_users FOREIGN KEY(user_id) REFERENCES users (id);

UPDATE alembic_version SET version_num='g6b0e3d82415' WHERE alembic_version.version_num = 'f5a9d2c71304';

-- ============================================================================
-- 第三段：新增面试题库来源、题目和采集运行记录
-- 执行前版本：g6b0e3d82415；执行后版本：h7c1e9f03526
-- ============================================================================
-- Running upgrade g6b0e3d82415 -> h7c1e9f03526

CREATE TABLE question_sources (
    id VARCHAR(36) NOT NULL COMMENT '来源配置主键 ID',
    name VARCHAR(200) NOT NULL COMMENT '数据源名称',
    author_name VARCHAR(200) NOT NULL COMMENT '来源作者或组织名称；未知时填写来源机构',
    source_type VARCHAR(16) NOT NULL COMMENT '来源类型：GITHUB/RSS',
    source_url VARCHAR(1000) NOT NULL COMMENT '仓库或 RSS 地址',
    source_url_hash VARCHAR(64) NOT NULL COMMENT '规范化来源 URL 的 SHA-256，用于唯一约束',
    owner VARCHAR(100) COMMENT 'GitHub 仓库所有者',
    repo VARCHAR(150) COMMENT 'GitHub 仓库名称',
    branch VARCHAR(150) COMMENT 'GitHub 同步分支',
    include_json JSON NOT NULL COMMENT '允许采集的目录和文件类型 JSON',
    permission_status VARCHAR(24) NOT NULL COMMENT '许可状态：AUTHORIZED/OPEN_LICENSE/METADATA_ONLY/PENDING/RESTRICTED',
    license_type VARCHAR(100) NOT NULL COMMENT '许可证标识；未知时 UNKNOWN',
    commercial_allowed BOOL NOT NULL COMMENT '是否允许商业用途',
    attribution_required BOOL NOT NULL COMMENT '是否要求署名',
    enabled BOOL NOT NULL COMMENT '是否启用定时采集',
    cursor_json JSON NOT NULL COMMENT '增量游标：ETag、RSS GUID、文件 SHA 等',
    last_crawl_at DATETIME COMMENT '最近采集时间 UTC',
    last_crawl_status VARCHAR(24) COMMENT '最近任务状态',
    last_error VARCHAR(500) COMMENT '最近错误摘要',
    created_at DATETIME NOT NULL COMMENT '创建时间 UTC',
    updated_at DATETIME NOT NULL COMMENT '更新时间 UTC',
    PRIMARY KEY (id),
    UNIQUE (source_url_hash)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='经许可登记的面试题采集来源与增量游标' COLLATE utf8mb4_0900_bin;

CREATE TABLE question_items (
    id VARCHAR(36) NOT NULL COMMENT '题目主键 ID',
    question_text TEXT NOT NULL COMMENT '清洗后的题目正文',
    question_type VARCHAR(80) NOT NULL COMMENT '题型分类',
    job_families_json JSON NOT NULL COMMENT '岗位族标签 JSON',
    skills_json JSON NOT NULL COMMENT '技能标签 JSON',
    company_labels_json JSON NOT NULL COMMENT '公开面经关联公司标签 JSON；不代表企业官方确认',
    position_codes_json JSON NOT NULL COMMENT '适用岗位编码 JSON',
    knowledge_points_json JSON NOT NULL COMMENT '考察知识点 JSON',
    experience_min_years INTEGER COMMENT '适用最低工作年限，单位年',
    experience_max_years INTEGER COMMENT '适用最高工作年限，单位年',
    assessment_objective VARCHAR(500) NOT NULL COMMENT '考察目标',
    reference_answer TEXT COMMENT '经审核的参考答案；未经审核时为空',
    scoring_criteria_json JSON NOT NULL COMMENT '经审核的评分标准 JSON',
    frequency_score INTEGER NOT NULL COMMENT '考察频率估计分值，0 至 100',
    language VARCHAR(12) NOT NULL COMMENT '题目语言',
    difficulty VARCHAR(16) NOT NULL COMMENT '难度：EASY/MEDIUM/HARD/UNKNOWN',
    normalized_hash VARCHAR(64) NOT NULL COMMENT '规范化正文 SHA-256',
    source_id VARCHAR(36) NOT NULL COMMENT '来源配置 ID',
    source_url VARCHAR(1500) NOT NULL COMMENT '原始文件或条目链接',
    source_path VARCHAR(1000) NOT NULL COMMENT '仓库路径或 RSS GUID',
    source_revision VARCHAR(100) COMMENT 'Git commit SHA 或更新时间',
    attribution VARCHAR(300) NOT NULL COMMENT '来源署名',
    license_type VARCHAR(100) NOT NULL COMMENT '入库时许可证快照',
    commercial_allowed BOOL NOT NULL COMMENT '入库时商业许可快照',
    attribution_required BOOL NOT NULL COMMENT '入库时署名要求快照',
    status VARCHAR(16) NOT NULL COMMENT '题目状态：ACTIVE/RESTRICTED/REJECTED',
    review_status VARCHAR(16) NOT NULL COMMENT '内容审核状态：PENDING/APPROVED/REJECTED',
    created_at DATETIME NOT NULL COMMENT '创建时间 UTC',
    updated_at DATETIME NOT NULL COMMENT '更新时间 UTC',
    PRIMARY KEY (id),
    UNIQUE (normalized_hash),
    FOREIGN KEY(source_id) REFERENCES question_sources (id)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='经许可采集并经审核后用于模拟面试的题目及来源快照' COLLATE utf8mb4_0900_bin;

CREATE INDEX ix_question_items_match ON question_items (status, question_type, difficulty);

CREATE TABLE question_crawl_runs (
    id VARCHAR(36) NOT NULL COMMENT '采集运行记录主键 ID',
    source_id VARCHAR(36) NOT NULL COMMENT '来源配置 ID',
    trigger_type VARCHAR(16) NOT NULL COMMENT '触发方式：SCHEDULED/MANUAL',
    status VARCHAR(16) NOT NULL COMMENT '状态：RUNNING/SUCCEEDED/PARTIAL/FAILED',
    scanned_count INTEGER NOT NULL COMMENT '扫描数，单位条',
    created_count INTEGER NOT NULL COMMENT '新增题数，单位道',
    duplicate_count INTEGER NOT NULL COMMENT '重复题数，单位道',
    failed_count INTEGER NOT NULL COMMENT '失败数，单位条',
    error_summary VARCHAR(1000) COMMENT '失败原因摘要',
    started_at DATETIME NOT NULL COMMENT '开始时间 UTC',
    finished_at DATETIME COMMENT '结束时间 UTC',
    PRIMARY KEY (id),
    FOREIGN KEY(source_id) REFERENCES question_sources (id)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='定时或人工触发的题库采集运行记录与计数' COLLATE utf8mb4_0900_bin;

UPDATE alembic_version SET version_num='h7c1e9f03526' WHERE alembic_version.version_num = 'g6b0e3d82415';


-- ============================================================================
-- 迁移后只读校验：版本应为 h7c1e9f03526；异常计数均应为 0。
-- ============================================================================
SELECT version_num AS migration_version FROM alembic_version;

SELECT COUNT(*) AS invalid_numeric_user_count
FROM users
WHERE id <> uid OR id < 10000000;

SELECT COUNT(*) AS invalid_uid_sequence_count
FROM user_uid_sequences
WHERE name = 'users'
  AND next_uid <= COALESCE((SELECT MAX(uid) FROM users), 9999999);

SELECT COUNT(*) AS missing_uid_sequence_count
FROM (SELECT 1 AS singleton) AS expected
WHERE NOT EXISTS (SELECT 1 FROM user_uid_sequences WHERE name = 'users');

SELECT COUNT(*) AS orphaned_legacy_user_count
FROM user_id_aliases AS a
LEFT JOIN users AS u ON u.id = a.user_id
WHERE u.id IS NULL;

-- 预期返回 5 张新增表，全部为 InnoDB / utf8mb4_0900_bin。
SELECT TABLE_NAME, ENGINE, TABLE_COLLATION, TABLE_COMMENT
FROM information_schema.TABLES
WHERE TABLE_SCHEMA = DATABASE()
  AND TABLE_NAME IN (
    'user_uid_sequences', 'user_id_aliases',
    'question_sources', 'question_items', 'question_crawl_runs'
  )
ORDER BY TABLE_NAME;

-- 用户关联字段校验：每一行的 orphan_count 都应为 0。
SELECT 'audit_logs.user_id' AS reference_column, COUNT(*) AS orphan_count
FROM `audit_logs` AS t LEFT JOIN users AS u ON u.id = t.`user_id`
WHERE t.`user_id` IS NOT NULL AND u.id IS NULL
UNION ALL
SELECT 'email_challenges.user_id' AS reference_column, COUNT(*) AS orphan_count
FROM `email_challenges` AS t LEFT JOIN users AS u ON u.id = t.`user_id`
WHERE t.`user_id` IS NOT NULL AND u.id IS NULL
UNION ALL
SELECT 'idempotency_records.user_id' AS reference_column, COUNT(*) AS orphan_count
FROM `idempotency_records` AS t LEFT JOIN users AS u ON u.id = t.`user_id`
WHERE t.`user_id` IS NOT NULL AND u.id IS NULL
UNION ALL
SELECT 'interview_credit_balances.user_id' AS reference_column, COUNT(*) AS orphan_count
FROM `interview_credit_balances` AS t LEFT JOIN users AS u ON u.id = t.`user_id`
WHERE t.`user_id` IS NOT NULL AND u.id IS NULL
UNION ALL
SELECT 'invitation_codes.user_id' AS reference_column, COUNT(*) AS orphan_count
FROM `invitation_codes` AS t LEFT JOIN users AS u ON u.id = t.`user_id`
WHERE t.`user_id` IS NOT NULL AND u.id IS NULL
UNION ALL
SELECT 'job_profiles.user_id' AS reference_column, COUNT(*) AS orphan_count
FROM `job_profiles` AS t LEFT JOIN users AS u ON u.id = t.`user_id`
WHERE t.`user_id` IS NOT NULL AND u.id IS NULL
UNION ALL
SELECT 'orders.user_id' AS reference_column, COUNT(*) AS orphan_count
FROM `orders` AS t LEFT JOIN users AS u ON u.id = t.`user_id`
WHERE t.`user_id` IS NOT NULL AND u.id IS NULL
UNION ALL
SELECT 'outbox_events.user_id' AS reference_column, COUNT(*) AS orphan_count
FROM `outbox_events` AS t LEFT JOIN users AS u ON u.id = t.`user_id`
WHERE t.`user_id` IS NOT NULL AND u.id IS NULL
UNION ALL
SELECT 'referral_registrations.invitee_id' AS reference_column, COUNT(*) AS orphan_count
FROM `referral_registrations` AS t LEFT JOIN users AS u ON u.id = t.`invitee_id`
WHERE t.`invitee_id` IS NOT NULL AND u.id IS NULL
UNION ALL
SELECT 'referral_registrations.inviter_id' AS reference_column, COUNT(*) AS orphan_count
FROM `referral_registrations` AS t LEFT JOIN users AS u ON u.id = t.`inviter_id`
WHERE t.`inviter_id` IS NOT NULL AND u.id IS NULL
UNION ALL
SELECT 'user_consents.user_id' AS reference_column, COUNT(*) AS orphan_count
FROM `user_consents` AS t LEFT JOIN users AS u ON u.id = t.`user_id`
WHERE t.`user_id` IS NOT NULL AND u.id IS NULL
UNION ALL
SELECT 'interviews.user_id' AS reference_column, COUNT(*) AS orphan_count
FROM `interviews` AS t LEFT JOIN users AS u ON u.id = t.`user_id`
WHERE t.`user_id` IS NOT NULL AND u.id IS NULL
UNION ALL
SELECT 'promotion_attributions.user_id' AS reference_column, COUNT(*) AS orphan_count
FROM `promotion_attributions` AS t LEFT JOIN users AS u ON u.id = t.`user_id`
WHERE t.`user_id` IS NOT NULL AND u.id IS NULL
UNION ALL
SELECT 'feedback.user_id' AS reference_column, COUNT(*) AS orphan_count
FROM `feedback` AS t LEFT JOIN users AS u ON u.id = t.`user_id`
WHERE t.`user_id` IS NOT NULL AND u.id IS NULL
UNION ALL
SELECT 'media_assets.user_id' AS reference_column, COUNT(*) AS orphan_count
FROM `media_assets` AS t LEFT JOIN users AS u ON u.id = t.`user_id`
WHERE t.`user_id` IS NOT NULL AND u.id IS NULL
UNION ALL
SELECT 'usage_ledger.user_id' AS reference_column, COUNT(*) AS orphan_count
FROM `usage_ledger` AS t LEFT JOIN users AS u ON u.id = t.`user_id`
WHERE t.`user_id` IS NOT NULL AND u.id IS NULL
UNION ALL
SELECT 'ai_call_logs.user_id' AS reference_column, COUNT(*) AS orphan_count
FROM `ai_call_logs` AS t LEFT JOIN users AS u ON u.id = t.`user_id`
WHERE t.`user_id` IS NOT NULL AND u.id IS NULL
UNION ALL
SELECT 'invitation_rewards.inviter_id' AS reference_column, COUNT(*) AS orphan_count
FROM `invitation_rewards` AS t LEFT JOIN users AS u ON u.id = t.`inviter_id`
WHERE t.`inviter_id` IS NOT NULL AND u.id IS NULL
UNION ALL
SELECT 'resume_assets.user_id' AS reference_column, COUNT(*) AS orphan_count
FROM `resume_assets` AS t LEFT JOIN users AS u ON u.id = t.`user_id`
WHERE t.`user_id` IS NOT NULL AND u.id IS NULL
UNION ALL
SELECT 'user_accounts.user_id' AS reference_column, COUNT(*) AS orphan_count
FROM `user_accounts` AS t LEFT JOIN users AS u ON u.id = t.`user_id`
WHERE t.`user_id` IS NOT NULL AND u.id IS NULL;
