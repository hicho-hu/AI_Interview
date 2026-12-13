# dev 与 prod 环境配置

项目根目录的 `.env.dev` 和 `.env.prod` 是本地配置文件，包含已有云服务凭证，已加入 Git 忽略规则，权限为 0600。应用默认读取当前工作目录的 `.env`，不会自动根据文件名切换环境。功能开关在所有环境行为一致，见 [开发初期的生产功能与任务执行](early-production.md)。

| 配置 | `.env.dev` | `.env.prod` |
|---|---|---|
| ENVIRONMENT | development | production |
| 数据库 | 本机 `127.0.0.1:3306`，`AI_Interview` 库 | 当前 RDS 的 `AI_Interview` 库 |
| Redis | 本机 `127.0.0.1:6379`，数据库 1 | 已提供的内网地址，数据库 0 |
| 文件存储 | 当前 OSS 私有 Bucket | 当前 OSS 私有 Bucket |
| AI | 当前 Qwen 配置 | 当前 Qwen 配置 |
| 邮件 | 可选择 preview / disabled / smtp | 同样可选择 preview / disabled / smtp |
| 短信 | 独立短信凭证；managed 模式，管台同步模板后启用 | 相同参数，需同步到服务器环境配置 |
| 地址和 CORS | 本地前端、后台及 API | 地址可选，允许 HTTP/HTTPS；跨域时填写 CORS |
| FFmpeg/FFprobe | 当前本机工具路径 | 使用部署服务器 PATH 中的工具 |

开发环境使用本机 MySQL 和 Redis，生产环境沿用云服务配置。Redis 仍按数据库 1/0 区分任务队列。两份文件目前复用同一个 OSS Bucket，因此文件存储尚未隔离；需要隔离文件时应为开发环境另行配置 Bucket。不要仅通过改变 `ENVIRONMENT` 区分业务数据。

## 开发环境

在项目根目录将开发配置复制为应用读取的文件：

```bash
cp .env.dev .env
.venv/bin/python -c "from app.core.config import Settings; Settings(); print('配置检查通过')"
.venv/bin/python -m scripts.start_local
```

`start_local` 会复用已经运行的服务；切换配置时，已运行的 API、Worker 和 Beat 需要先优雅停止，再启动，才能加载新配置。

## 生产环境待填项

打开 `.env.prod`，先填写其中 `TODO` 标注的配置：

- `SECRET_KEY`：原配置存在可用于生产的有效值时沿用，否则留空待填。
- `ENCRYPTION_KEY`：合法的 Fernet 密钥；用于加密业务字段和管理员 MFA。

`PUBLIC_BASE_URL` 和 `WEB_BASE_URL` 不作为生产启动的必填项，也不强制 HTTPS。它们只用于生成链接，不决定服务监听地址：前者生成本地文件访问链接，后者生成邀请和推广链接。保留默认值时使用本机开发地址；显式留空时生成相对链接，例如 `/api/v1/local-objects/...` 和 `/login?...`。

前后端部署在同一台服务器时，可由反向代理用同一个域名提供 Web，并将 `/api/` 请求转发到后端。此时两个地址可填相同的对外根地址，或留空使用同源相对链接。填入的是用户浏览器实际访问的地址，不能将服务器的 `localhost` 当作远程用户的访问地址。服务监听地址和端口由 Uvicorn 启动参数配置。

同一台服务器使用不同端口或不同域名仍属于跨域，需要在 `CORS_ORIGINS` 中填写允许访问 API 的前端和后台 Origin，用英文逗号分隔。需要对外分享完整邀请链接时，应填写实际的 `WEB_BASE_URL`；需要第三方服务访问本地文件时，应填写可被其访问的 `PUBLIC_BASE_URL`。

邮箱用户入口已于 2026-12-10 移除。历史 MAIL_MODE、SMTP 与 REGISTRATION_EMAIL_MOCK_ENABLED 配置不能恢复邮箱登录、注册或绑定；旧邮件环境参数仅保留配置兼容。

阿里云短信使用 `SMS_ALIYUN_ACCESS_KEY_ID` / `SMS_ALIYUN_ACCESS_KEY_SECRET`，独立于 OSS 密钥。`SMS_MODE=managed` 使用管台维护的分用途模板；先执行 Alembic 迁移，再同步模板并启用。`disabled` 可在环境级强制关闭，签名审核通过后仍须完成运营商实名报备。`.venv/bin/python -m scripts.check_sms --probe` 只读检查阿里云签名/模板，不发送短信。配置和账号流程的接入范围见 [阿里云短信验证码通道](sms.md)。

已有业务数据时必须先确认原来的 `SECRET_KEY` 和 `ENCRYPTION_KEY`，不要直接生成新值替换：`SECRET_KEY` 还参与邮箱及身份 HMAC 查找，修改会影响已有账号登录；`ENCRYPTION_KEY` 改变后无法解密旧数据。全新部署才生成新密钥；旧部署未显式设置 `ENCRYPTION_KEY` 时，还需保留从旧 `SECRET_KEY` 派生的加密密钥。

从部署服务器检查内网 Redis 的可达性；该地址需要服务器处在可访问它的 VPC 网络中。RDS 地址沿用已提供的连接地址，未推测另一条内网地址。

填写后可以先只校验配置，不连接云服务：

```bash
.venv/bin/python -c "from app.core.config import Settings; Settings(_env_file='.env.prod'); print('生产配置检查通过')"
```

选择的服务缺少必需参数时，该检查会失败。配置完整后复制为服务器上的 `.env`，启动 API 即可由内置执行器处理任务；`scripts.start_local` 支持所有环境，用于完整启动 API、Worker、Beat。只有 `TASK_FALLBACK_ENABLED=false` 时，才必须另外运行 Celery Worker/Beat。

当前 `docker-compose.yml` 是本机 MySQL/Redis/MinIO 的开发方案，固定覆盖部分环境变量。仅使用 `docker compose --env-file .env.prod` 不能将它变为云服务生产部署。自建容器部署时须让 API、Worker、Beat、迁移进程都加载同一份生产配置，并安装 FFmpeg/FFprobe。

## 验证范围

`ENVIRONMENT` 不再单独禁用模拟购买、邮件预览、体验登录、本地文件访问或内置任务执行。模拟购买由 `MOCK_PAYMENT_ENABLED` 控制，默认可用。各类供应商参数按所选服务校验；`PUBLIC_BASE_URL` 和 `WEB_BASE_URL` 不阻止启动。部署后仍需验证实际 RDS、Redis、OSS、AI 或 SMTP 的连通性。修改环境文件不会迁移或修改数据库、Redis、OSS 数据。
