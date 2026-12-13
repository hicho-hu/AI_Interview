# 2026-12-13 短信接入数据库变更备份

本地已迁移到 o4d8f607ac93 并初始化5个已审核模板，通道已启用，无需重复执行。主网尚未执行本次迁移和模板初始化。

- 01_sms_schema_mysql.sql：已有 n3c7e5f69b82 库的增量结构 SQL，新增3张表、user_accounts 的3个字段及唯一索引；包括 Alembic 版本标记。与 alembic upgrade head 二选一，仅执行一次。MySQL DDL 不能用事务保证整体回滚，升级前请按现有流程备份目标库。
- 02_local_applied_config_reference_only.sql：本地已实际执行的模板配置快照，仅供核对；引用本地管理员及配置 ID，不要导入主网。
- sms-integration.md：五类模板、部署、权限、验证码规则及运营商报备排查说明。

主网部署最新后端/Web/管台，服务器设置私有 SMS_ALIYUN_ACCESS_KEY_ID、SMS_ALIYUN_ACCESS_KEY_SECRET 以及 SMS_MODE=managed，保留原 SECRET_KEY/ENCRYPTION_KEY。迁移后重启后端，在管台「平台管理 → 短信服务」同步阿里云模板并开启；也可在目标环境运行 python -m scripts.setup_sms --apply --enable（使用该环境已有超级管理员，自动关联正确 ID）。不要使用全量建表 SQL 覆盖已有库。

模板及签名已审核不等于运营商实名报备已完成。本次真实用户注册短信回执为 PORT_NOT_REGISTERED，需要在阿里云签名管理核对报备状态，处理后再验证实际送达。排查过程没有重复发送短信。

本包不含 AccessKey、Secret、真实用户手机号、验证码、令牌或管理员密码。
