# 阿里云短信验证码与模板管理

2026-12-13 已接入手机号注册、验证码登录、密码登录、绑定登录手机号、双号验证换绑及验证码重置密码。Web 开屏提供「手机号登录 / 体验账号」，个人中心提供手机号安全设置；邮箱入口继续关闭。管台「平台管理 → 短信服务」（`/sms`）管理五类用途的模板映射、启停、配置版本、发送记录及操作审计。

## 已验证的签名与模板

签名：**杭州超创慧果智能科技**。以下资源已通过阿里云只读 API 核验审核状态、关联签名及验证码变量 `${code}`，正文有效期均为5分钟。

|业务用途|模板名称|模板 Code|
|---|---|---|
|REGISTER|用户注册验证码|SMS_512811381|
|LOGIN|手机号登录验证码|SMS_512851365|
|BIND_PHONE|绑定手机号验证码|SMS_512801310|
|CHANGE_PHONE|修改手机号验证码|SMS_512891332|
|RESET_PASSWORD|找回密码验证码|SMS_512896325|

本地已执行迁移并导入以上五个配置，通道已开启。主网需要部署最新后端、Web、管台并单独迁移、初始化，修改本机 `.env.prod` 不会更新服务器。

**审核通过不保证运营商已完成实名报备。** 2026-12-13 20:51 的用户注册请求被阿里云受理，随后通过 `QuerySendDetails` 查得 `SendStatus=2`、`ErrCode=PORT_NOT_REGISTERED`，该次短信实际发送失败。需在阿里云「短信服务 → 国内消息 → 签名管理」核对签名的运营商报备结果；报备异常请携带发送时间、BizId、错误码向阿里云提交工单。系统记录的 `SENT / 已提交` 仅表示阿里云接受请求，不能视为终端送达，详见 [官方回执错误码](https://help.aliyun.com/zh/sms/developer-reference/delivery-receipt-error-codes) 和 [签名报备说明](https://help.aliyun.com/zh/sms/announcement-on-sms-real-name-reporting-status-update)。排查时未重复发送短信。

## 环境配置与部署

短信专用密钥独立于 OSS 密钥，仅通过服务器私有环境配置提供。真实值不写入代码、SQL、接口响应或日志：

```dotenv
SMS_MODE=managed
SMS_ALIYUN_ACCESS_KEY_ID=<短信专用AccessKey>
SMS_ALIYUN_ACCESS_KEY_SECRET=<短信专用Secret>
SMS_TIMEOUT_SECONDS=8
SMS_DAILY_LIMIT=1000
```

`managed` 使用数据库内的分用途配置；新库通道默认关闭，配置就绪后由管台启用。`disabled` 是环境级强制关闭，管台不能绕过。旧 `aliyun` 模式仍支持环境内单模板传输配置校验，生产建议使用 `managed`。环境变量变更需重启后端，模板映射变更发布后即时生效。开发 Compose 已透传这些参数，生产自定义 Compose 也须传入。

保留既有 `SECRET_KEY`、`ENCRYPTION_KEY`：手机号查找、挑战记录及历史加密数据依赖它们，不应在升级时替换。

升级已有环境（原版本 `n3c7e5f69b82`）：

```bash
.venv/bin/alembic upgrade head
```

当前完整后端还包括反馈迁移 `p5e9a718bd04` 和 [微信账号迁移 `q6fa829ce15`](wechat-phone-accounts.md)。仅手工执行短信单项SQL不会补齐这些后续结构；尤其新代码查询短信挑战时需要微信迁移新增的 `context_hash`。推荐直接升级到当前head，手工执行时按各文件前置版本依次执行。

若需要手工 SQL，可执行 [增量 SQL](sql/update_20261213_sms_accounts_mysql.sql)，与 Alembic 二选一。该文件含迁移标记更新，不应重复执行。新增 `sms_channels`、`sms_template_configs`、`sms_challenges` 三张表，以及 `user_accounts` 三个已验证手机号字段和唯一索引；均带中文数据库注释。旧未验证联系手机号不会自动转换为登录身份。

迁移后登录管台，打开「平台管理 → 短信服务」，依次点击「同步阿里云模板」「开启短信服务」。首次同步仅按唯一、已审核的同名模板初始化缺失用途；后续同步不覆盖已发布配置。也可在目标服务器执行：

```bash
.venv/bin/python -m scripts.setup_sms --apply --enable
.venv/bin/python -m scripts.check_sms --probe
```

脚本要求目标库已有启用的超级管理员，使用本环境管理员记录操作审计，不创建或重置管理员。执行回执及配置 SQL 保存到被 Git 忽略的 `var/run/sms/`，其中管理员和配置 ID 仅适用于执行环境，不能直接跨库重放。`setup_sms` 不带 `--apply` 只读查看当前状态。

## 管台能力

- 业务模板：分别选择已审核签名、验证码模板、验证码变量、固定字符串参数、有效期及启用状态。固定参数为 JSON 对象，不能覆盖验证码变量；有效期60至300秒。
- 云端签名与模板：同步、查看审核状态和完整正文。新增签名、修改云端正文仍须到阿里云提交审核，通过后同步并选用。
- 配置版本：每次发布生成新版本，已发送验证码继续沿用原有效期和用途。
- 发送记录：仅展示脱敏手机号、用途、提交状态、回执和脱敏错误码；不展示验证码或登录令牌。
- 操作记录：保留操作者、资源、时间和原因。写操作需要 `sms:write`，查询需要 `sms:read`；审计角色只读。

密钥不通过管台编辑或返回。同步需要 `dysms:QuerySmsSignList`、`dysms:QuerySmsTemplateList` 权限；发送需要 `dysms:SendSms`；排查运营商回执需 `dysms:QuerySendDetails`。本地只读检查不会发信：

```bash
.venv/bin/python -m scripts.check_sms
.venv/bin/python -m scripts.check_sms --probe
# 单独检查旧环境单模板传输配置
.venv/bin/python -m scripts.check_sms --environment-only
```

## 账号与验证码约束

用户必须主动注册或在登录状态下验证绑定手机号。注册保留邀请码、推广参数，初始权益及归因在同一事务执行；既有账号绑定保留 UID、权益和历史记录。换绑同时验证原手机号、新手机号；绑定、换绑、重置密码更新会话版本，旧会话失效。

挑战、配额及消费状态落关系库，Redis 清空不能清除限流。验证码有效期默认300秒，单手机号60秒1次、每小时5次、每天10次；来源 IP 每小时20次；全局每天默认1000次，可通过 `SMS_DAILY_LIMIT` 设置。包括失败和不确定的提交都会占用发送限额；每个验证码最多尝试5次。

发送与消费接口均要求 `Idempotency-Key`。发信先提交唯一预留记录，再执行一次 SDK 请求；网络响应丢失应复用原键查询结果，不自动重发。阿里云 `SendSms` 本身不提供幂等，SDK 自动重试已关闭，使用 HTTPS、证书验证和有界超时。`UNKNOWN` 表示结果不确定，如实际收到验证码仍可验证。

手机号和成功消费结果加密存储，验证码只存 HMAC，不存明文；错误次数独立提交，不会随 HTTP 400 回滚。消费成功同键同请求可恢复原结果，不重复注册、发权益或变更身份。个人数据删除会清除相关短信敏感字段。

公开接口包括 `/auth/methods`、`/auth/sms-code`、`/auth/phone-register`、`/auth/phone-login`、`/auth/phone-password-login`、`/auth/phone-password-reset`。个人中心使用 `/users/me/sms-code`、`/users/me/phone-binding`、`/users/me/phone-change`，均按当前用户鉴权。旧邮箱接口保持404。

## 验证

`tests/test_phone_accounts.py` 覆盖用途隔离、限流、超时幂等、错误次数持久化、注册奖励、会话撤销、双号换绑、隐私删除、并发发送与注册。`tests/test_sms.py` 验证传输协议、异常脱敏及权限；`tests/test_sms_migrations.py` 验证 Alembic upgrade/downgrade、中文注释及 SQL 可重现。MySQL 验证使用临时数据库，浏览器测试及自动化测试均模拟短信传输，不向真实号码发送短信。实际运营商送达状态须以回执为准。
