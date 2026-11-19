# 2026-11-20 题库增量同步 SQL 备份

本轮开发跨11月19日至20日完成。增量文件适用于 l1a5c3d47960 → m2b6d4e58a71，本地和云端均需迁移；与 Alembic upgrade head 二选一。更早的云端版本使用 Alembic 完整升级链。新增5张同步状态表，保留既有题库与用户数据。

schema_full_mysql.sql 仅用于空库；不含业务数据或凭证。部署说明见项目 docs/question-sync.md。

校验：shasum -a 256 -c SHA256SUMS。
