-- 用户主键及20处用户外键改为BIGINT：f5a9d2c71304 -> g6b0e3d82415。
-- 必须先停止 API / Worker / Beat 并备份数据库；MySQL DDL 会隐式提交。
-- users.id沿用已分配的uid，旧UUID仅保存在user_id_aliases兼容映射中。
-- 原文件路径及加密内容保持不变；捕获并恢复现有外键名称及删除/更新规则。
-- 与 alembic upgrade head 选择一种；执行一次，勿用于已迁移结构。
SET NAMES utf8mb4;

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
