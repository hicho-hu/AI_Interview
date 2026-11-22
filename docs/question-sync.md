# 本地采集与云端题库增量同步

本地继续使用本机MySQL和Redis采集。独立同步Worker扫描题库公开数据快照，分批发送到 `https://121.41.206.87/api/v1/question-sync/batches`；云端同一事务内保存数据和幂等回执。本地收到匹配回执后才更新确认清单。同步不依赖采集是否已达到5001道目标，积压会继续发送。

## 本地已准备的配置

本次已经在本机`.env`和`.env.dev`启用同步、填写云端地址，并生成独立随机同步凭证。开发数据库和Redis连接保持本地。凭证保存在Git忽略文件中，不进入源码包或SQL备份。

`var/run/question-sync/cloud-receiver.env` 是应当合并到云端现有环境的接收配置，文件权限0600。不要整体覆盖云端原来的`.env`，尤其保留原来的DATABASE_URL、REDIS_URL、SECRET_KEY、ENCRYPTION_KEY和AI/对象存储配置。同步凭证与业务加密密钥互不复用。

本机`.env.prod`也已合并接收开关，可作为配置参考；不能用它覆盖已有云端业务密钥。云端应设置：

```dotenv
QUESTION_COLLECTION_ENABLED=false
QUESTION_SYNC_ENABLED=false
# 值从本机受保护的cloud-receiver.env合并，此处不展示真实凭证。
QUESTION_SYNC_RECEIVE_KEYS={"local-question-collector":"<独立同步凭证>"}
QUESTION_SYNC_AUTO_APPROVE=true
```

`QUESTION_SYNC_AUTO_APPROVE=true`表示采用本地已有内容审核结果：本地PENDING仍然PENDING，本地APPROVED的新题可直接上线；它不会把所有采集题自动批准。云端已有题目和后续人工审核、编辑、下线始终受到冲突保护。希望云端再审的新题可将此项设为false。

## 云端部署顺序

1. 备份云端数据库，确认当前`alembic_version`，停止旧后端进程以避免混用不同版本。
2. 将本次后端代码部署到云端，包括app、alembic及新的迁移文件。本次无需更新Web或管台前端。可使用本次生成的后端部署源码包；包内不含环境文件、业务数据、简历或音视频。
3. 合并接收配置，保留云端现有业务连接和加密密钥。
4. 在云端后端的Python环境执行 `python -m alembic upgrade head`。目标版本为`m2b6d4e58a71`。若使用SQL，`docs/sql/update_20261119_question_sync_mysql.sql`仅适用于已在`l1a5c3d47960`的库；更早版本优先使用Alembic完整升级链。两种方式二选一。
5. 按现有部署方式重启API、通用Worker和Beat，确保进程加载新配置。云端关闭采集和发送，不需要新增采集/同步Worker；本机采集与同步Worker独立运行。
6. 确认反向代理允许上述路径的POST，且请求体限制不少于2MB。云端接收接口就绪后，本地会自动重试已保存的批次。

云端接收鉴权使用 `Authorization: Bearer ...` 和 `X-Question-Sync-Client`。`GET /api/v1/question-sync/status`也使用相同凭证，返回该采集客户端自己的接收批次数、管理题目数及最近接收时间。

## 本地操作

```bash
# 首次配置（本次已执行；再次执行会沿用已有同步凭证）
.venv/bin/python -B -m scripts.sync_questions setup --url https://121.41.206.87/api
# 查看待同步实体数、确认题目数、冲突数及安全错误码
.venv/bin/python -B -m scripts.sync_questions status
# 云端部署后立即重试，最多连续发送5批
.venv/bin/python -B -m scripts.sync_questions run --max-batches 5
```

正常情况下Beat每分钟检查是否应同步；没有积压时按300秒间隔检查目录变化，有积压时每轮最多连续发送3批。独立`question-sync`队列和Worker避免采集下载阻塞同步。`scripts.start_local`与`restart_local`已经管理该进程。失败按60秒至3600秒退避，重启后保留原批次继续发送。机器休眠时暂停，恢复后续传。

管台鉴权接口 `GET /api/v1/admin/question-bank/sync` 提供本机发送状态。日志为`var/logs/sync.log`。当前云端尚未部署新接口时，`SYNC_HTTP_404`表示等待接收端上线，本地已确认数量仍为0，不代表已同步成功。

## 增量、去重和人工数据保护

- 来源按URL哈希，公司及岗位按稳定code，题目按规范化正文SHA256定位；两端UUID可以不同，云端会重建外键和来源指纹。
- 每轮比较内容快照，只发送变化的实体。题目快照包含完整公司/岗位关系，关联删除也能被发现，不依赖问题表updated_at。来源采集游标、任务租约和运行记录不发送到云端。
- 批次发送前持久化。云端已写入但回执丢失时，继续发送完全相同的批次，云端返回原回执；同批次号携带不同内容会被拒绝。本地新变化在旧批次确认后继续发送。
- 云端已有的题目、来源配置、公司、岗位和索引不被接管或覆盖，结果记为PRESERVED。通过同步新建的数据记录管理客户端与云端基线；云端后续有人工变化时记为CONFLICT，保留云端内容，不强制覆盖。
- 下线通过题目状态或来源权限变更同步；英文题在接收端也强制为RESTRICTED。同步不是整库复制或双向复制；物理删除不会被当作删除云端业务记录的指令。云端物理删除过的同步实体也不会被自动重建。
- METADATA_ONLY来源只保存标题链接索引；未获准正文不会绕过云端的来源许可校验。用户、订单、回答、报告、简历、音视频、账号密码和来源include_json/游标均不在同步协议中。

状态中的entity包含来源、公司、岗位、题目和索引，不能当成题目数量。`confirmed_questions`才是已确认题目数量，包含保留云端既有题目的确认；它不等同于云端已发布数量。冲突单独计数，不伪装成成功写入。

## 数据库变更与验证

新增5张独立表：`question_sync_targets`、`question_sync_states`、`question_sync_batches`用于本机；`question_sync_receipts`、`question_sync_entities`用于云端。两边安装同一迁移，既有题库和用户表结构不变。所有新字段和表均有中文COMMENT，原历史快照不变。

验证覆盖双独立MySQL库的ID映射、断网与确认丢失、重复请求、批次边界、关联删除、云端人工状态保护、客户端隔离、事务整体回滚、HTTPS及重定向保护、字段白名单、英文过滤和Alembic升级/回滚。

自2026-11-22起，本地采集开启自动上线：通过既有质量和来源校验的新题直接写为APPROVED，沿用云端已启用的`QUESTION_SYNC_AUTO_APPROVE=true`同步上线。新采集正常题目不再依赖人工审批；已拒绝、下线和云端人工维护的数据继续受保护。改造位于本地采集侧，当前主网接收协议和表结构无需更新。
