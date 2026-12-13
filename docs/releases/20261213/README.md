# 2026-12-13 主网更新包

本包整理本次短信账号、邮箱入口移除、问题反馈、登录页及法律页面、权益套餐页面和9.9元新手体验包的配置与数据库更新。代码需要同时发布后端、Web、管台三个仓库；本包不替代代码发布。

本地已升级至 `p5e9a718bd04`，五类短信模板已初始化，9.9元体验包已上架。本次未连接或修改主网，也未提交、推送代码。包内不含真实密钥、生产连接串、用户资料或本地管理员ID。

## 文件与执行范围

|文件|用途|
|---|---|
|`config/backend.env.delta.example`|合并到服务器已有私有配置的新增参数|
|`config/frontend.build.env.example`|Web、管台的公开构建参数说明|
|`sql/00_preflight.sql`|更新前只读确认目标库、迁移版本、结构|
|`sql/10_product_eligibility_if_needed.sql`|可选前置迁移：`m2b6d4e58a71 → n3c7e5f69b82`|
|`sql/20_sms_accounts.sql`|短信账号迁移：`n3c7e5f69b82 → o4d8f607ac93`|
|`sql/30_feedback_center.sql`|问题反馈迁移：`o4d8f607ac93 → p5e9a718bd04`|
|`sql/40_starter_trial.sql`|只新增9.9元新手体验包，不改表结构|
|`sql/90_verify.sql`|更新后的只读结构及配置验收|
|`SHA256SUMS`|包内文件校验值，解压后可执行 `sha256sum -c SHA256SUMS`|

**表结构更新使用 Alembic 或手工增量 SQL，二选一。** 已有业务库不要执行全量建表或初始数据 SQL。手工结构 SQL 包含 Alembic 版本标记更新，不可重复执行，也不能跳过前置版本直接执行。

## 1. 准备代码与配置

三个仓库推送、服务器拉取最新代码后，保留服务器现有的数据库备份和私有配置。仅把配置增量中的短信参数合并进去：

```dotenv
SMS_MODE=managed
SMS_ALIYUN_ACCESS_KEY_ID=<服务器私有配置中填写短信专用AccessKey>
SMS_ALIYUN_ACCESS_KEY_SECRET=<服务器私有配置中填写短信专用Secret>
SMS_TIMEOUT_SECONDS=8
SMS_DAILY_LIMIT=1000
INITIAL_CREDITS=3
```

`INITIAL_CREDITS=3` 对应登录页的“注册即送3次通用面试权益”，只影响之后新注册的用户；不会给存量用户补发。问题反馈不需要新增开关或额外环境变量。邮箱入口已从代码移除，旧 `SMTP_* / MAIL_MODE` 参数不能恢复入口，不需要删除历史账号或邮箱字段。

沿用主网原有 `DATABASE_URL`、`REDIS_URL`、`SECRET_KEY`、`ENCRYPTION_KEY`、OSS和AI配置；不要用本地 `.env` 覆盖。现有登录身份散列及加密资料依赖原密钥。本地私有 `.env.prod` 的变更不会自动同步到服务器，也未放入本包。

容器部署时，API、Worker、Beat及迁移/初始化命令必须加载同一份生产配置。`docker compose --env-file` 主要提供 Compose 变量替换；服务仍需用 `env_file:` 或 `environment:` 把参数注入容器。旧 `environment:` 中的同名值会覆盖 `env_file:`，需一起核对。

**仓库根目录的 `docker-compose.yml` 是开发配置，固定使用本机配套 MySQL/Redis/MinIO。请沿用服务器现有生产 Compose，不能只加 `--env-file .env.prod` 就当作生产部署。**

后端 Dockerfile 已补充复制 `scripts/`，需重建镜像后才能在容器中执行下面的初始化命令。Web Dockerfile 支持 `VITE_API_BASE_URL`、`VITE_ENABLE_DEV_LOGIN` 构建参数；管台支持 `VITE_API_BASE_URL`。参数在构建时生效，改运行中 Nginx 容器的环境变量不能修改已生成的前端文件。

## 2. 更新数据库结构

先在主网目标数据库执行 `sql/00_preflight.sql`，确认连接的库及 `alembic_version`。迁移期间暂停业务写入，避免旧、新进程交叉使用结构。MySQL DDL会隐式提交，失败后不能依赖事务整体回滚。

推荐在已加载生产环境变量的最新版后端镜像中执行：

```bash
alembic current
alembic upgrade head
alembic current
```

最终版本应为 **`p5e9a718bd04`**。不要对已经包含新结构的库直接 `alembic stamp` 来掩盖迁移失败。

如果选择手工 SQL，根据原版本执行：

|主网原版本|依次执行的结构SQL|
|---|---|
|`m2b6d4e58a71`|`10` → `20` → `30`|
|`n3c7e5f69b82`|`20` → `30`|
|`o4d8f607ac93`|`30`|
|`p5e9a718bd04`|无需再次执行结构SQL|
|更早版本、无版本记录或结构与版本不符|先核对历史迁移，使用 Alembic 按迁移链升级；本包不是任意旧库的一键补丁|

手工执行使用一个正确选库的MySQL连接，遇错停止；不要使用 `mysql --force`。`40_starter_trial.sql` 是独立商品数据，升级结构后仍需执行它或下一节的套餐脚本。

结构变化：短信新增 `sms_channels / sms_template_configs / sms_challenges` 三表，`user_accounts` 新增已验证手机号散列、密文、验证时间和唯一索引；问题反馈复用 `feedback`，允许匿名 `user_id=NULL`，新增页面路径、提交幂等及IP散列四列和唯一索引。所有新增字段和表均带中文COMMENT。历史账号、反馈、订单和权益保留。

## 3. 初始化短信与新手体验包

以下命令在**已加载主网配置的最新版后端容器内**运行，要求目标库已有启用的超级管理员；脚本使用目标环境管理员记录审计，不创建账号或重置密码。

```bash
python -m scripts.setup_sms --apply --enable
python -m scripts.check_sms --probe
python -m scripts.setup_starter_trial --apply
```

短信脚本查询阿里云已审核签名、模板并保存用途映射；不发送验证码。也可登录管台「平台管理 → 短信服务」，同步模板并开启通道。若目标库已有同用途配置，脚本保留已有配置，需在管台核对最新版本；不能将本机 `var/run/sms/` 的SQL直接重放到主网。

|用途|模板Code|
|---|---|
|注册 REGISTER|`SMS_512811381`|
|登录 LOGIN|`SMS_512851365`|
|绑定 BIND_PHONE|`SMS_512801310`|
|换绑 CHANGE_PHONE|`SMS_512891332`|
|找回密码 RESET_PASSWORD|`SMS_512896325`|

签名为 **杭州超创慧果智能科技**，变量为 `code`，有效期300秒。凭证需具备 `dysms:QuerySmsSignList`、`dysms:QuerySmsTemplateList`、`dysms:SendSms`；排查回执还需 `dysms:QuerySendDetails`。模板映射保存在数据库，managed模式不需要用环境变量设置单个 `SMS_TEMPLATE_CODE`。

套餐脚本只新增并发布 `STARTER_TRIAL`：**¥9.90、VIP 1天、文字/语音/视频各1次**。面试次数长期有效，VIP从支付成功起计时，不自动续费。仅注册7天内且从未成功支付的用户可购买，与其他新手礼包共享首单资格，退款不恢复资格。

也可以**改用** `sql/40_starter_trial.sql` 新增套餐，不必再运行套餐脚本。该SQL自动选取主网已有启用的超级管理员，无本地外键引用，支持重复执行；已有 `STARTER_TRIAL` 任意版本时保留原配置。返回 `CREATED` 或 `EXISTING_SKU_PRESERVED` 后核对配置；`MISSING_ACTIVE_SUPER_ADMIN` 表示未创建成功。不要为新增一个套餐重新运行全量套餐替换或初始数据脚本。

## 4. Docker发布命令示例

下面以服务名 `api / worker / beat` 为例。**先把路径和服务名改成服务器现有生产部署的实际值**；确保 Compose 的应用服务确实注入该生产配置，且其中 `build:` 指向最新代码。镜像发布型部署则先发布并拉取新镜像，再执行同样的容器内命令。

```bash
prod_compose=/实际部署路径/compose.prod.yml
prod_env=/实际私有配置路径/backend.env

docker compose -f "$prod_compose" --env-file "$prod_env" build api worker beat
docker compose -f "$prod_compose" --env-file "$prod_env" run --rm --no-deps api alembic current
docker compose -f "$prod_compose" --env-file "$prod_env" stop api worker beat
docker compose -f "$prod_compose" --env-file "$prod_env" run --rm --no-deps api alembic upgrade head
docker compose -f "$prod_compose" --env-file "$prod_env" run --rm --no-deps api python -m scripts.setup_sms --apply --enable
docker compose -f "$prod_compose" --env-file "$prod_env" run --rm --no-deps api python -m scripts.check_sms --probe
docker compose -f "$prod_compose" --env-file "$prod_env" run --rm --no-deps api python -m scripts.setup_starter_trial --apply
docker compose -f "$prod_compose" --env-file "$prod_env" up -d --no-deps --force-recreate api worker beat
```

每步确认成功后再执行下一步；已有采集/同步独立容器按原拓扑更新同版本代码，不要额外启动重复Beat。无需清空Redis或重新同步全库。

Web与管台使用各自现有生产构建流程重建、重建容器。若使用 `docker build`，可按实际策略传入公开参数：

```bash
# 在Web仓库执行；体验入口开关沿用主网既有策略，与后端DEV_LOGIN_ENABLED配套。
docker build --build-arg VITE_API_BASE_URL=/api/v1 --build-arg VITE_ENABLE_DEV_LOGIN=true -t ai-interview-web:20261213 .
# 在管台仓库执行；同源部署的基础地址为空，代码自行追加/api/v1/admin。
docker build --build-arg VITE_API_BASE_URL= -t ai-interview-admin:20261213 .
```

前端 `VITE_*` 都是公开内容，不可传入短信AccessKey、数据库密码等秘密。两端 `.dockerignore` 已排除私有 `.env*` 文件；本次新增参数不改变现有Nginx代理拓扑，继续保留服务器已配置的API上游。

## 5. 验收与已知事项

执行 `sql/90_verify.sql`：版本为p5、三张短信表存在、五类用途均有启用配置、反馈用户关联可空、两项唯一索引存在、体验包价格990分/VIP1天/三类次数各1/首单限制7天且已上架。该SQL只读，不展示用户资料或密钥。

API `/health/ready` 应可用；检查 `/api/v1/auth/methods`。Web核对手机号登录/注册、赠3次提示、法律页面及按钮对齐；匿名提交问题反馈后，管台「工作空间 → 问题反馈」可见匿名记录；登录提交则应关联真实UID。管台可切换待处理/处理完成/无需处理，普通财务角色无反馈处理权限。体验包可见于套餐列表，已付费或注册超过7天用户不可购买。

**短信送达仍有供应商侧待办：** 本地最近一次真实注册请求被阿里云受理，但运营商回执为 `PORT_NOT_REGISTERED`（未完成实名报备）。迁移、模板审核通过或界面显示“已提交”不代表用户已收到短信；需要在阿里云签名管理中完成运营商实名报备，再用受控的一次真实注册验证送达。排查见[阿里云回执错误码](https://help.aliyun.com/zh/sms/developer-reference/delivery-receipt-error-codes)及[签名报备说明](https://help.aliyun.com/zh/sms/announcement-on-sms-real-name-reporting-status-update)。

反馈表存在匿名记录时，降级到旧 `user_id NOT NULL` 结构会被迁移主动拒绝，不能删除匿名记录或伪造用户来回滚。优先保留新结构回滚应用版本；需回退数据时使用经过确认的备份方案。套餐回退在管台下架即可，保留已付订单与已发权益。
