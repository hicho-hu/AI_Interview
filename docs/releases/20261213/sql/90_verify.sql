-- 更新后只读验收；应为p5e9a718bd04。无用户资料、验证码或密钥输出。
SELECT DATABASE() AS selected_database, version_num AS current_alembic_revision FROM alembic_version;
SELECT TABLE_NAME, TABLE_COMMENT FROM information_schema.TABLES
WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME IN ('sms_channels','sms_template_configs','sms_challenges')
ORDER BY TABLE_NAME;
SELECT TABLE_NAME, COLUMN_NAME, COLUMN_TYPE, IS_NULLABLE, COLUMN_COMMENT
FROM information_schema.COLUMNS
WHERE TABLE_SCHEMA=DATABASE() AND (
 (TABLE_NAME='user_accounts' AND COLUMN_NAME IN ('login_phone_hash','login_phone_encrypted','phone_verified_at')) OR
 (TABLE_NAME='feedback' AND COLUMN_NAME IN ('user_id','page_path','submission_key_hash','submission_hash','ip_hash')) OR
 (TABLE_NAME='product_skus' AND COLUMN_NAME IN ('new_user_only','new_user_window_days'))
) ORDER BY TABLE_NAME, ORDINAL_POSITION;
SELECT TABLE_NAME, INDEX_NAME, NON_UNIQUE, COLUMN_NAME FROM information_schema.STATISTICS
WHERE TABLE_SCHEMA=DATABASE() AND INDEX_NAME IN ('uq_account_login_phone','uq_feedback_submission_key')
ORDER BY TABLE_NAME, INDEX_NAME, SEQ_IN_INDEX;
SELECT id, enabled, synced_at FROM sms_channels;
SELECT cfg.purpose, cfg.version, cfg.enabled, cfg.sign_name, cfg.template_code, cfg.code_variable, cfg.ttl_seconds
FROM sms_template_configs AS cfg
JOIN (SELECT purpose, MAX(version) AS version FROM sms_template_configs GROUP BY purpose) AS latest
ON cfg.purpose=latest.purpose AND cfg.version=latest.version ORDER BY cfg.purpose;
SELECT code, version, name, amount_minor, currency, vip_days, interview_credits,
       new_user_only, new_user_window_days, status
FROM product_skus WHERE code='STARTER_TRIAL' ORDER BY version DESC;
