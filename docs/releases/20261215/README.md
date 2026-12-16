# 2026-12-15 小程序统一账号与本地交互修复

后端与微信小程序需一起发布。Web本次仅调整开发依赖预构建，修复本地简历上传首次加载ali-oss时的 `504 Outdated Optimize Dep`。

## 数据库

新增迁移 `q6fa829ce15`，原版本为 `p5e9a718bd04`。新增微信身份、短期登录请求两表，以及 `sms_challenges.context_hash`、相关唯一约束与IP时间限流索引，均包含中文注释。新微信身份先取得短期待注册凭证，验证手机号后再创建用户或关联已有Web手机号账号；不会重复发放注册权益。

本地已升级。主网此前已更新到p5，本次仍需在加载目标生产配置的最新版后端镜像中执行：

```bash
alembic upgrade head
alembic current
```

最终应为 `q6fa829ce15`。手工方式可执行 [本次增量SQL](../../sql/update_20261215_wechat_accounts_mysql.sql)，与Alembic二选一，执行前备份。已有业务库不要执行全量建表SQL。已存在微信账号关联或专属验证码时，降级会主动拒绝删除映射关系。

沿用现有 `WECHAT_APP_ID / WECHAT_APP_SECRET`、`SMS_*`、主网数据库及业务加密密钥；不需要新增短信模板，也不需要修改 `QUESTION_*` 云端接收参数。升级结构后再重建API、Worker，发布匹配的小程序版本；旧客户端不能完成新增手机号注册步骤。既有微信账号保留原UID与数据。

## 本地模型与面试准备

本机 `.env / .env.dev` 的 `PROVIDER_MODEL` 已切换为 `qwen4-max`，API与主Worker已重载；ASR和TTS模型沿用原配置。本机 `.env.prod` 和云端配置没有自动切换。若主网也选用该文本模型，需要在实际注入API、Worker的私有环境中设置 `PROVIDER_MODEL=qwen4-max` 并重建/重启相关服务。

适配器对qwen4-max使用 `enable_thinking=false`，以减少交互式问题与报告的等待；调用ID及参数见 [阿里云模型文档](https://www.alibabacloud.com/help/en/model-studio/qwen4-max)。

面试准备现在只向AI请求问题与简历岗位关联，不再要求AI填写服务端分析元数据；返回的同名冗余元数据会被丢弃，真实问题仍经过Pydantic和事实校验。单题主题偏离时，优先选取满足规划约束的题库题，否则使用有事实依据、再次验证通过的模板题修正该题，保留其余有效题目。题数、任职事实、JD证据、重复问题等约束继续生效。

本地原卡住的面试已通过原状态机和额度预占逻辑重试，完成准备并进入READY；未新建面试或重复发放权益。

## 验证

后端全量测试通过，微信账号、并发去重、中文注释及升级/降级另用临时MySQL库验证；小程序单元测试、原生WXML/WXSS编译与320/375/430宽度的117种页面场景通过。自动化短信使用模拟传输，不向真实号码发送短信。微信注册与跨端账号规则详见 [统一账号说明](../../wechat-phone-accounts.md)。
