# 首次启动基础数据

先用 [建表 SQL](sql/ai_interview_mysql.sql) 或 `alembic upgrade head` 建立最新结构，再导入初始化数据。两份 SQL 分别负责结构和基础配置。

[初始化 SQL 模板](sql/init_ai_interview_mysql.sql) 包含超级管理员、5 个已发布权益套餐、邀请奖励规则及首次初始化审计。它只补充缺失数据，不修改已有账号的密码、MFA、角色和状态；同一 SKU 只要有任意商品版本就跳过；已有任何邀请规则版本就保留现行规则。请在启动 API/Worker 和开放流量之前，用一个数据库连接执行。

## 生成可以直接导入的 SQL

在项目根目录运行：

```bash
.venv/bin/python -m scripts.export_initial_data_sql
```

生成的两个文件都位于 Git 忽略的 `var/bootstrap/`，权限为 0600：

- `init_ai_interview_mysql.sql`：可直接导入的初始化 SQL，包含随机盐的 scrypt 密码散列。
- `admin-bootstrap.json`：登录名、随机初始密码，以及启用 MFA 时的验证器密钥和 URI。默认账号为 `admin`，角色为 `SUPER_ADMIN`。

生成器只生成文件，不连接数据库。重复运行不会覆盖已生成的文件；为另一套环境生成时，用 `--output-dir var/bootstrap-rds` 指定独立目录。`--login-name` 和 `--display-name` 可修改账号和显示名；可通过环境变量 `ADMIN_BOOTSTRAP_PASSWORD` 指定 12 至 128 位密码，勿将密码放进命令行参数或提交到仓库。

MFA 由 `ADMIN_MFA_REQUIRED=true` 或 `--enable-mfa` 启用，与 `ENVIRONMENT` 无关。生成前须配置目标应用使用的同一套 `SECRET_KEY` / `ENCRYPTION_KEY`，否则应用无法解密 MFA。将凭证文件的 `mfa_uri` 或 `mfa_secret` 录入验证器，登录时提供六位动态码。已启用 MFA 的账号仍需动态码，不会因关闭全局强制开关而免除验证。

## 导入 RDS

先在 RDS 中创建 `ai_interview` 数据库，并确保执行账号具备所需建表和数据读写权限；当前机器需可连接该地址。使用 MySQL 客户端交互输入 RDS 数据库密码：

```bash
# 全新空库建表；若已经通过 Alembic 建好表，跳过这一条。
mysql --default-character-set=utf8mb4 \
  -h YOUR_RDS_HOST -P 3306 \
  -u YOUR_RDS_USER -p ai_interview < docs/sql/ai_interview_mysql.sql

# 初始化基础数据。
mysql --default-character-set=utf8mb4 \
  -h YOUR_RDS_HOST -P 3306 \
  -u YOUR_RDS_USER -p ai_interview < var/bootstrap/init_ai_interview_mysql.sql
```

不要使用 `--force`；遇到错误应停止并回滚。SQL 使用事务，全部成功后提交；未完成事务的连接关闭时会回滚。如果使用数据库图形工具，需要同一连接执行所有语句，发生错误后执行 `ROLLBACK`，不要继续执行 `COMMIT`。首次导入结果应为 `admins_created=1`、`products_created=5`、`invitation_configs_created=1`，再次导入三个数量均为 0。

已有同名管理员时保留其原始凭证；本次新生成的密码不会重置这个账号。新增套餐和邀请规则要求这个账号为启用状态的超级管理员，同名账号为其他角色或被禁用时，请改用已有启用的超级管理员登录名生成 SQL。

## 默认套餐与邀请规则

套餐价格及次数由 `app/modules/billing/catalog.py` 统一配置，当前版本为 `20261206-growth-v2`：

| SKU | 名称 | 售价（元） | 面试次数 | VIP 天数 |
|---|---|---:|---|---:|
| SINGLE | 单次补充包 | 9.90 | 通用 1 次，任选文字/语音/视频 | 0 |
| STARTER | 新手7天启航包 | 19.90 | 文字 1 + 语音 1 + 视频 1 | 7 |
| PACK_10 | 30天求职冲刺包 | 59.90 | 文字 4 + 语音 4 + 视频 2 | 30 |
| MONTHLY | 90天求职进阶包 | 129.00 | 文字 8 + 语音 8 + 视频 4 | 90 |
| VIP_MONTHLY | 真题VIP月卡 | 29.90 | 不含模拟面试次数 | 30 |

初始版本为 1，状态为 `PUBLISHED`，原价等于售价，币种 CNY。`MONTHLY` 保留历史 SKU 编码，当前显示为 90 天进阶包、类型为 QUARTER。VIP 按 `vip_days` 实际生效；面试次数一次发放、长期有效，不按月补发、不自动续费。已有运营配置优先，全部下线时不重新开放默认商品。替换旧配置使用 `python -m scripts.setup_pricing_catalog --apply`，要求当前库有启用的超级管理员；执行记录和本地回退 SQL 保存在 `var/run/package-redesign/`。

邀请配置初始版本为 1，活动开启，每成功邀请 1 名验证邮箱并注册的新用户，双方各获得 1 次文字面试。普通注册的基础额度仍由 `.env` 的 `INITIAL_CREDITS` 控制，在注册时创建，不预建业务用户或余额。

## 角色与其他首次启动配置

角色权限由 `app/modules/admin/security.py` 的 `PERMISSIONS` 和 `ROLE_LABELS` 定义，系统没有独立角色、菜单、权限关联表。SQL 注释列出当前 6 个角色及其权限树；超级管理员登录后可调用 `GET /api/v1/admin/roles` 获取现有权限矩阵，无需插入权限表。初始化只创建一个超级管理员，其余人员账号通过后台按需创建。

真实支付配置需要商户参数和应用加密，因此不预填虚构商户记录。OSS、RDS、Redis、AI 和邮件服务在后端 `.env` 配置；`STORAGE_BACKEND=oss` 使用已有 OSS 参数。把 `DATABASE_URL` 的主机改成 RDS 后，还须填写实际 RDS 用户名和密码；密码中的特殊字符需 URL 编码。配置变更后需重启 API、Worker 和 Beat 才会生效。

共享 SQL 模板不含凭证。如果通过图形工具直接使用它，需要先在同一连接设置 `@bootstrap_admin_password_hash`（由应用的 `password_hash()` 生成）和 `@bootstrap_admin_mfa_secret_encrypted`（开发环境可为 NULL）。推荐使用生成器输出的本地完整文件。
