# 数字用户 UID

`users.id` 是从 `10000000` 开始递增的 BIGINT 主键，`users.uid` 与主键相同，数据库通过 CHECK 约束保证一致。账号、订单、面试、额度、邀请等 20 处用户外键也使用 BIGINT。API 的 `id`、`user_id`、`uid`、`user_uid` 使用十进制字符串，避免浏览器整数精度问题。用户端个人中心、管台用户列表、面试及订单中的用户编号均展示完整 UID，不截断前八位。管台支持按 UID 搜索用户、面试和订单，用户详情、冻结和补发权益接口支持数字 UID。

`g6b0e3d82415` 将原 UUID 主键及用户外键替换为已分配的数字 UID，并保留 `user_id_aliases` 兼容映射。旧令牌和旧用户链接通过映射解析到当前数字主键；订单归属、面试记录及邀请关系随迁移更新。包含用户编号的权益幂等键、管理员幂等作用域、审计资源标识和用户删除任务也会转换，避免重试后重复发放权益。面试、订单、文件等资源自身的记录 ID 保留原规则。

历史 OSS/本地文件的对象路径不改名，授权时校验旧路径归属映射；新文件使用数字用户目录。个人信息接口的 `storage_owner_key` 仅供浏览器延续原有录音和购买重试缓存分区，已有用户对应旧 UUID，新用户等于数字 ID。权限校验仍以当前数字主键检查资源 owner 和管理员权限。

编号由 `user_uid_sequences` 的数据库行锁分配，与创建用户处在同一事务中；并发、多进程注册不重复，失败事务回滚分配结果。重复登录保持原 UID，删除账号不回收编号。历史用户（包括冻结和已删除账号）按 `created_at, id` 排序补齐，新注册用户从历史最大 UID 的下一位开始。

应用新代码前，先优雅停止 API、Worker、Beat，在已配置的开发数据库运行：

```bash
.venv/bin/python -m alembic upgrade head
.venv/bin/python -m scripts.start_local
```

全新数据库可使用重新生成的 `docs/sql/ai_interview_mysql.sql`；它包含编号序列初始值。已有 `f5a9d2c71304` 数据库可停服、备份后执行 `docs/sql/update_numeric_user_primary_keys_mysql.sql`，与 Alembic 二选一；更旧结构建议使用 Alembic 按版本升级。增量 SQL 可通过 `.venv/bin/python -m scripts.export_schema_sql --kind numeric-user-keys` 重新生成。

MySQL 迁移会捕获用户外键名称及更新/删除规则，停服期间重写用户主键及关联字段，转换类型后恢复并验证外键。业务记录数量和已分配 UID 保持不变。降级到 `f5a9d2c71304` 时，对有历史映射的用户恢复原 UUID，新创建的数字用户保留数字形式的字符串主键；降级必须同时回退应用代码。继续降到 `e913c5ab7d20` 会删除 UID 和序列，再次升级将重新分配编号，因此已有对外 UID 上线后不应通过该降级来撤销。
