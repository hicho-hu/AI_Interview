# 2026-11-19 数据库变更 SQL 备份

包含本轮跨 11 月 18 日至 19 日的数据库变更。岗位 JD 自动填充、下拉样式、记录/报告 Tab、完整简历预览等前端调整没有新增数据库结构。

- `update_20261119_all_changes_mysql.sql`：已有公司/岗位题库版本 `i8d2f0a14637` 升级至 `l1a5c3d47960`，含 VIP、真题会话、解锁奖励、反馈、异步复盘任务及采集计划；初始化 59.90 元/30 天 VIP 月卡和 300 秒/5001 道采集目标；按本地快照下线 268 道英文题，保留审核状态。
- `schema_full_mysql.sql`：当前完整表结构，只用于空库，不含业务数据或凭证。
- `rollback_english_questions_mysql.sql`（如存在）：仅恢复本次英文题下线前的状态，不回滚结构。
- `earlier_company_position_changes/`：较早的公司/岗位结构与存量关联 SQL，仅供尚未更新对应版本的环境按文件说明执行，不应在当前库重复执行。

执行前先查询 `SELECT version_num FROM alembic_version;`。本地开发库已为目标版本，无需重复执行。增量文件有起始版本检查；已到 j9/k0 的环境使用对应单独迁移文件或 Alembic。SQL 手动升级与 `alembic upgrade head` 二选一。MySQL DDL 隐式提交，执行前应备份目标库。新增表和字段均保留中文 COMMENT。

本备份没有导出用户、订单、回答、真实简历或录音等业务数据。英文题下线快照使用本地题目 ID；异库同题 ID 不同则不会命中。VIP 商品已有同编码时不覆盖管台配置；采集计划已有记录时不覆盖进度及租约。

校验：`shasum -a 256 -c SHA256SUMS`。

## 20:50追加：新采集题目的岗位关联与质量修正

`update_20261119_question_positions_repair_mysql.sql` 为本地71条待审核新题的修正快照：43道补齐岗位，26条介绍/答案等非题目内容改为RESTRICTED，21道Spring Cloud Alibaba产品文档的错误公司关联改为UNVERIFIED，2道缺乏岗位证据继续待审核。三组计数有重叠；不修改原有已审核题目。新统计口径要求存在启用岗位关联，本轮有效大厂中文题220道。无需表结构变更。

`rollback_20261119_question_positions_repair_mysql.sql` 用于撤销本轮数据修正，须在进一步人工编辑前使用。两份SQL已在隔离MySQL验证应用、回滚和重复应用；数据ID为本地快照，异库不存在对应待审核题目时跳过。它们是已有l1版本上的独立数据更新，不要重新执行建表增量。

## 22:19追加：按用户要求批量审批上线

`approve_20261119_pending_questions_mysql.sql` 对本批45道ACTIVE、PENDING有效中文题执行APPROVED；另根据原始公开面经上下文，补齐Echo题的Go岗位及事务四特性题的后端岗位。管台API逐题审核，保存45条审核和2条岗位变更审计。当前有效中文题486道均已审核，大厂公司与岗位可筛选真题222道。

21道公司出处缺乏依据的技术题保留UNVERIFIED公司标记，不伪装成阿里公司真题；已隔离的英文题和26条非题目内容保持下线。`rollback_20261119_pending_approval_mysql.sql` 为本轮回滚，不修改题目正文或结构。

## 非GitHub来源登记

`register_20261119_web_question_channels_mysql.sql` 登记牛客、小林coding公开面经来源索引，以及力扣企业题库待授权入口。本次新增12条标题/链接/公司索引，没有导入这些站点的题目正文，也不计入5001道目标。牛客与小林来源为METADATA_ONLY；力扣为PENDING、未启用。来源权限和正文采集状态应分别核实。

## TesterHome、多渠道定时更新与测试岗位题目

`update_20261119_testing_channels_mysql.sql` 包含 TesterHome、牛客、小林coding的公开来源目录配置及索引，以及 verolls/SDET_interview 的78道MIT许可中文测试题正文与测试工程师/测试负责人关联。78道题均已通过内容审核，未虚构公司归属，可用于模拟面试；公司维度真题列表仍只收录具有公司来源依据的题目。许可证原文见 `SDET_interview_LICENSE.txt`。

该文件是 l1 版本之上的数据更新，不新增表或字段。重复导入及不同来源ID的场景已在隔离MySQL库验证；已有来源保留许可、启停及增量游标，已有题目保留人工审核与上下线状态。来源目录配置会同步本次适配器设置。请保留来源署名和许可证。

`approve_20261119_testing_questions_mysql.sql` / `rollback_20261119_testing_approval_mysql.sql` 为这78道题本轮审批及审批回滚语句；后者只撤销内容审核，不删除题目或岗位关联。与上方已含APPROVED快照的数据文件按需要选用。

后台仍为300秒一轮、目标5001道有效大厂中文题；公开网页索引和通用测试题单独统计，不充抵大厂题目目标。核验时共有564道ACTIVE、APPROVED中文题，其中有效公司/岗位大厂真题222道；测试岗位通用题78道。TesterHome目前保存标题、链接和公司索引，正文授权未确认；力扣保持待授权、未启用。
