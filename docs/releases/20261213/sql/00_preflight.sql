-- 更新前只读检查；先由数据库客户端选择主网目标库。无业务数据写入。
SELECT DATABASE() AS selected_database, VERSION() AS mysql_version;
SELECT version_num AS current_alembic_revision FROM alembic_version;
SELECT TABLE_NAME, TABLE_COMMENT FROM information_schema.TABLES
WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME IN
('user_accounts','sms_channels','sms_template_configs','sms_challenges','feedback','product_skus')
ORDER BY TABLE_NAME;
SELECT TABLE_NAME, COLUMN_NAME, COLUMN_TYPE, IS_NULLABLE, COLUMN_COMMENT
FROM information_schema.COLUMNS
WHERE TABLE_SCHEMA=DATABASE() AND (
 (TABLE_NAME='user_accounts' AND COLUMN_NAME IN ('login_phone_hash','login_phone_encrypted','phone_verified_at')) OR
 (TABLE_NAME='feedback' AND COLUMN_NAME IN ('user_id','page_path','submission_key_hash','submission_hash','ip_hash')) OR
 (TABLE_NAME='product_skus' AND COLUMN_NAME IN ('new_user_only','new_user_window_days'))
) ORDER BY TABLE_NAME, ORDINAL_POSITION;
SELECT COUNT(*) AS active_super_admin_count FROM admin_users
WHERE `role`='SUPER_ADMIN' AND status='ACTIVE';
