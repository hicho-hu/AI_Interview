-- 2026-11-18 中文大厂题五分钟采集计划：k0f4b2c36859 -> l1a5c3d47960。
-- 新增持久化目标、进度及租约；题目来源、正文及人工审核规则不变。
-- 与Alembic升级二选一；配置启用使用python -m scripts.collect_questions start。
SET NAMES utf8mb4;

-- Running upgrade k0f4b2c36859 -> l1a5c3d47960

CREATE TABLE question_collection_jobs (
    id VARCHAR(40) NOT NULL COMMENT '系统采集计划标识，如big-tech-cn；非用户私有资源',
    enabled BOOL NOT NULL COMMENT '是否启用定时采集；达到目标后自动关闭',
    interval_seconds INTEGER NOT NULL COMMENT '两轮采集启动间隔，单位秒；默认300秒即5分钟',
    target_count INTEGER NOT NULL COMMENT '停止采集的去重有效中文大厂题目总数，单位道；默认5001',
    company_codes_json JSON NOT NULL COMMENT '目标公司编码数组，关联interview_companies.code；仅有明确公司关联的题目计数',
    status VARCHAR(24) NOT NULL COMMENT '计划状态：WAITING=等待，RUNNING=采集中，TARGET_REACHED=已达目标，DISABLED=未启用',
    last_count INTEGER NOT NULL COMMENT '最近统计的有效题目数量，单位道；不重复计算多公司关联',
    discovery_cursor INTEGER NOT NULL COMMENT '开源来源自动发现游标，用于轮换检索词与页码，避免重复停留在首页',
    batch_sources INTEGER NOT NULL COMMENT '每轮最多处理的数据源数量，单位个；控制负载与运行时间',
    discovery_enabled BOOL NOT NULL COMMENT '是否自动发现并登记具有允许许可证的公开中文面经仓库',
    lease_token VARCHAR(36) COMMENT '本轮执行租约令牌UUID；防止旧执行实例覆盖新一轮状态',
    lease_until DATETIME(6) COMMENT '本轮执行租约到期时间UTC；异常退出后可重新接管',
    last_started_at DATETIME(6) COMMENT '最近一轮启动时间UTC',
    last_finished_at DATETIME(6) COMMENT '最近一轮结束时间UTC',
    next_run_at DATETIME(6) COMMENT '下一轮允许启动时间UTC',
    summary_json JSON NOT NULL COMMENT '最近运行摘要JSON，含新增数、语言过滤数、来源运行结果和历史英文下线数',
    last_error VARCHAR(1000) COMMENT '最近一轮的错误摘要；不含凭证与用户私人数据',
    created_at DATETIME(6) NOT NULL COMMENT '计划创建时间UTC',
    updated_at DATETIME(6) NOT NULL COMMENT '计划最后更新时间UTC',
    PRIMARY KEY (id),
    CONSTRAINT ck_collection_job_limits CHECK (interval_seconds >= 60 AND target_count > 0 AND batch_sources BETWEEN 1 AND 30)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='中文大厂面试题持续采集计划，持久化定时规则、去重目标、进度与防重入租约；题目仍按原审核规则发布' COLLATE utf8mb4_0900_bin;

UPDATE alembic_version SET version_num='l1a5c3d47960' WHERE alembic_version.version_num = 'k0f4b2c36859';
