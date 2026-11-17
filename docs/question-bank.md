# 面试题知识库与自动采集

## 数据与合规流程

- 管理员在运营后台 API 登记 GitHub 仓库或 RSS，并填写作者、许可、商用权限、署名要求和标签。来源 URL 必须是 HTTPS。
- RSS 仅在授权且确认商业使用时采集 feed 摘要；GitHub 仓库会核对实际 SPDX 许可证，只允许 MIT、Apache-2.0、BSD-2-Clause、BSD-3-Clause、ISC、CC0-1.0。
- 未确认许可、仅元数据许可、受限来源不会下载正文。每道题保留来源、作者、许可快照、修订号和内容哈希。
- 新题先标记为待审核。管理员审核通过后，题目才会被 AI 面试官选用。署名要求会在提问文本中展示作者和来源域名。
- 公司标签描述公开面经所关联的公司，不代表企业官方确认。管理员应只为经核实的题目配置公司标签。

## 采集和 API

Celery Beat 每周日 UTC 03:00 增量采集已启用来源；运营管理员可针对单一来源发起异步采集。GitHub 按文件 SHA 增量读取，RSS 按 GUID 增量读取；题目通过规范化 SHA-256 去重。

管理端 API（需要 `question:read` 或 `question:write` 权限）：

- `GET/POST /api/v1/admin/question-bank/sources`
- `PATCH /api/v1/admin/question-bank/sources/{source_id}`
- `POST /api/v1/admin/question-bank/sources/{source_id}/crawl`
- `GET /api/v1/admin/question-bank/items`、`PATCH /api/v1/admin/question-bank/items/{item_id}/review`
- `GET /api/v1/admin/question-bank/runs`

示例来源 `include_json` 可配置 `include`、`exclude`、`company_labels`、`position_codes` 和 `job_families`。例如：

```json
{"include":["*.md"],"exclude":["docs/archive/*"],"company_labels":["阿里巴巴"],"position_codes":["JAVA_BACKEND"],"job_families":["BACKEND"]}
```

## 面试选题

创建面试时，服务按目标岗位、JD 画像、简历技术栈和最近两家公司的经历匹配已审核题目，并将题目 ID、来源和匹配理由保存在加密面试计划中。题目使用时展示署名。回答后如需补充下一道主问题，会重新结合此前回答与已问问题筛选题库；无匹配题时由现有 AI 题目生成流程补足。面试追问继续依据候选人的实际回答动态生成。

## 本地运维

- 迁移：`alembic upgrade head`
- 导出完整建库 SQL：`python scripts/export_schema_sql.py --kind bootstrap`
- 导出本变更增量 SQL：`python scripts/export_schema_sql.py --kind question-bank`
- Worker 与 Celery Beat 需要同时运行；可选设置 `GITHUB_TOKEN` 以提升 GitHub API 额度。

## 公司与岗位数据模型（2026-11-18）

公司与岗位均使用独立目录及多对多关联，不把某个题目固定归属于唯一公司或岗位。

```mermaid
erDiagram
    interview_companies ||--o{ question_company_links : "公司题目关联"
    question_items ||--o{ question_company_links : "可关联多家公司"
    interview_positions ||--o{ question_position_links : "岗位适用题目"
    question_items ||--o{ question_position_links : "可适用多个岗位"
    question_sources ||--o{ question_source_entries : "来源条目"
    interview_companies ||--o{ question_source_entries : "公开资料索引"
    question_items o|--o{ question_source_entries : "获准题目或仅索引"
```

- `interview_companies`：公司编码、名称、集团全称、别名、官网、可选 logo、业务领域、简介、排序和展示状态。初始化阿里巴巴、腾讯、字节跳动、百度、京东、华为、美团。
- `interview_positions`：岗位编码、岗位名称、岗位族和适用范围。覆盖通用后端、Java、Python、Go、前端、测试工程师、测试负责人、AI 算法、AI 应用、SRE、C/C++及通用沟通。
- `question_company_links`：题目与公司关联，同时记录公开面经、官方公开资料或待核验等关联依据及证据链接。公司关联不代表企业官方内部题库。
- `question_position_links`：题目的真实适用岗位关联；面试服务通过此表过滤题目，JSON 标签作为展示缓存同步维护。
- `question_source_entries`：公司与来源链接索引；受限、非商业或授权不明的材料只保存必要标题、路径和原始链接，不读取或保存题目正文。

岗位过滤先于相关性排序。服务先识别招聘岗位，再按 `question_position_links` 过滤可用技术题，之后结合 JD、简历技术栈、最近两家公司和回答进行排序。仅标记为行为面试的 `GENERAL` 题可跨岗位使用。未识别岗位或无匹配题时沿用 AI 生成流程，不用其他岗位的技术题补足。

同题被不同获准来源采集时，正文继续去重，公司、岗位与来源关联继续补充，不覆盖已存在的公司。未经授权来源的目录索引数量与可用题目数量分开展示。

### 管理与前端展示接口

- `GET/POST /api/v1/admin/question-bank/companies`
- `PUT /api/v1/admin/question-bank/companies/{company_id}`
- `GET /api/v1/admin/question-bank/positions`
- `PUT /api/v1/admin/question-bank/items/{item_id}/catalog`：在同一事务更新题目公司、证据链接和适用岗位。
- `GET /api/v1/admin/question-bank/items?company_id=...&position_code=PYTHON_BACKEND`
- `GET /api/v1/admin/question-bank/source-entries?company_id=...`
- `GET /api/v1/question-bank/companies`、`GET /api/v1/question-bank/positions`
- `GET /api/v1/question-bank/companies/{company_id或code}/questions?position_code=PYTHON_BACKEND`：仅返回已审核、许可有效的正文；来源索引和待审题不会公开展示。

管台菜单“公司与岗位题库”提供公司信息、岗位分类、题目关联、公司来源索引和采集来源管理。用户端未来的题库页面可复用上述公开接口。

### 迁移与已有数据

```bash
.venv/bin/alembic upgrade head
.venv/bin/python -m scripts.setup_question_catalog
```

第二步登记公司来源目录，按文档和技术语言补齐已有题目的岗位关联，保留已有审核状态；重复执行不覆盖已经维护的岗位关系。

独立增量 SQL：`docs/sql/update_20261118_question_catalog_mysql.sql`，与 Alembic 迁移二选一。完整建库 SQL 已同步更新。旧版 `schema_docs_v1.py` 和既有迁移快照保持历史语义。

公司资料官网依据：[阿里巴巴](https://www.alibabagroup.com/)、[腾讯](https://www.tencent.com/zh-cn/)、[字节跳动](https://www.bytedance.com/)、[百度](https://home.baidu.com/)、[京东](https://www.jd.com/)、[华为](https://www.huawei.com/cn/)、[美团](https://www.meituan.com/)。来源目录：[0voice 经典题索引](https://github.com/0voice/interview_internal_reference)、[0voice 校招资料](https://github.com/0voice/Campus_recruitment_interview_questions)、[国内公司面经索引](https://github.com/wBingwei/companies-real-interview-questions)及已登记的牛客原帖；其中非商业及授权不明来源按仅元数据范围接入。

### 存量公司归属补齐

```bash
.venv/bin/python -m scripts.backfill_question_company_evidence
```

该命令读取现有获准资料的明确公司章节或公司标注，匹配已存在的题目正文哈希，再补充公司关联与原始证据链接。不会根据技术关键词、参考答案里提到的公司或题目风格推测公司。公开面经章节标为 `PUBLIC_REPORT`；仅有“高频公司”等未核验声明时标为 `UNVERIFIED`，不进入前端公开公司题数，也不作为 AI 的公司匹配依据。当前已维护公司范围中没有明确关联的题目作为通用题展示。

所有新采集题目沿用同样的公司章节识别规则；正文去重后继续累积来源与公司关联。维护岗位关系时默认保留人工设置；确需重新分类已有岗位关系，可显式运行 `python -m scripts.setup_question_catalog --reclassify-positions`，该选项会覆盖已有岗位关联。

常用查询：

```sql
-- 公司和岗位目录
SELECT id, code, name, website_url, industry FROM interview_companies ORDER BY sort_order;
SELECT id, code, name, family FROM interview_positions ORDER BY sort_order;

-- 题目与公司的关联依据
SELECT q.id, q.question_text, c.name AS company_name,
       l.association_type, l.evidence_url
FROM question_items q
JOIN question_company_links l ON l.question_id = q.id
JOIN interview_companies c ON c.id = l.company_id;

-- 题目实际适用岗位
SELECT q.id, q.question_text, p.code AS position_code, p.name AS position_name
FROM question_items q
JOIN question_position_links l ON l.question_id = q.id
JOIN interview_positions p ON p.id = l.position_id;
```
