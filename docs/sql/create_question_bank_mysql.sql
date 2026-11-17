-- 合规面试题库增量 SQL：g6b0e3d82415 -> h7c1e9f03526。
-- 仅新增来源、题目和采集运行表；执行前停止 API / Worker / Beat。
-- 与 alembic upgrade head 选择一种执行；MySQL DDL 会隐式提交。
-- 题目需许可登记且人工审核通过后才会进入候选人面试。
SET NAMES utf8mb4;

CREATE TABLE question_sources (
	id VARCHAR(36) NOT NULL COMMENT '来源配置主键 ID',
	name VARCHAR(200) NOT NULL COMMENT '数据源名称',
	author_name VARCHAR(200) NOT NULL COMMENT '来源作者或组织名称；未知时填写来源机构',
	source_type VARCHAR(16) NOT NULL COMMENT '来源类型：GITHUB/RSS',
	source_url VARCHAR(1000) NOT NULL COMMENT '仓库或 RSS 地址',
	source_url_hash VARCHAR(64) NOT NULL COMMENT '规范化来源 URL 的 SHA-256，用于唯一约束',
	owner VARCHAR(100) COMMENT 'GitHub 仓库所有者',
	repo VARCHAR(150) COMMENT 'GitHub 仓库名称',
	branch VARCHAR(150) COMMENT 'GitHub 同步分支',
	include_json JSON NOT NULL COMMENT '允许采集的目录和文件类型 JSON',
	permission_status VARCHAR(24) NOT NULL COMMENT '许可状态：AUTHORIZED/OPEN_LICENSE/METADATA_ONLY/PENDING/RESTRICTED',
	license_type VARCHAR(100) NOT NULL COMMENT '许可证标识；未知时 UNKNOWN',
	commercial_allowed BOOL NOT NULL COMMENT '是否允许商业用途',
	attribution_required BOOL NOT NULL COMMENT '是否要求署名',
	enabled BOOL NOT NULL COMMENT '是否启用定时采集',
	cursor_json JSON NOT NULL COMMENT '增量游标：ETag、RSS GUID、文件 SHA 等',
	last_crawl_at DATETIME COMMENT '最近采集时间 UTC',
	last_crawl_status VARCHAR(24) COMMENT '最近任务状态',
	last_error VARCHAR(500) COMMENT '最近错误摘要',
	created_at DATETIME NOT NULL COMMENT '创建时间 UTC',
	updated_at DATETIME NOT NULL COMMENT '更新时间 UTC',
	PRIMARY KEY (id),
	UNIQUE (source_url_hash)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='经许可登记的面试题采集来源与增量游标' COLLATE utf8mb4_0900_bin;

CREATE TABLE question_items (
	id VARCHAR(36) NOT NULL COMMENT '题目主键 ID',
	question_text TEXT NOT NULL COMMENT '清洗后的题目正文',
	question_type VARCHAR(80) NOT NULL COMMENT '题型分类',
	job_families_json JSON NOT NULL COMMENT '岗位族标签 JSON',
	skills_json JSON NOT NULL COMMENT '技能标签 JSON',
	company_labels_json JSON NOT NULL COMMENT '公开面经关联公司标签 JSON；不代表企业官方确认',
	position_codes_json JSON NOT NULL COMMENT '适用岗位编码 JSON',
	knowledge_points_json JSON NOT NULL COMMENT '考察知识点 JSON',
	experience_min_years INTEGER COMMENT '适用最低工作年限，单位年',
	experience_max_years INTEGER COMMENT '适用最高工作年限，单位年',
	assessment_objective VARCHAR(500) NOT NULL COMMENT '考察目标',
	reference_answer TEXT COMMENT '经审核的参考答案；未经审核时为空',
	scoring_criteria_json JSON NOT NULL COMMENT '经审核的评分标准 JSON',
	frequency_score INTEGER NOT NULL COMMENT '考察频率估计分值，0 至 100',
	language VARCHAR(12) NOT NULL COMMENT '题目语言',
	difficulty VARCHAR(16) NOT NULL COMMENT '难度：EASY/MEDIUM/HARD/UNKNOWN',
	normalized_hash VARCHAR(64) NOT NULL COMMENT '规范化正文 SHA-256',
	source_id VARCHAR(36) NOT NULL COMMENT '来源配置 ID',
	source_url VARCHAR(1500) NOT NULL COMMENT '原始文件或条目链接',
	source_path VARCHAR(1000) NOT NULL COMMENT '仓库路径或 RSS GUID',
	source_revision VARCHAR(100) COMMENT 'Git commit SHA 或更新时间',
	attribution VARCHAR(300) NOT NULL COMMENT '来源署名',
	license_type VARCHAR(100) NOT NULL COMMENT '入库时许可证快照',
	commercial_allowed BOOL NOT NULL COMMENT '入库时商业许可快照',
	attribution_required BOOL NOT NULL COMMENT '入库时署名要求快照',
	status VARCHAR(16) NOT NULL COMMENT '题目状态：ACTIVE/RESTRICTED/REJECTED',
	review_status VARCHAR(16) NOT NULL COMMENT '内容审核状态：PENDING/APPROVED/REJECTED',
	created_at DATETIME NOT NULL COMMENT '创建时间 UTC',
	updated_at DATETIME NOT NULL COMMENT '更新时间 UTC',
	PRIMARY KEY (id),
	UNIQUE (normalized_hash),
	FOREIGN KEY(source_id) REFERENCES question_sources (id)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='经许可采集并经审核后用于模拟面试的题目及来源快照' COLLATE utf8mb4_0900_bin;

CREATE INDEX ix_question_items_match ON question_items (status, question_type, difficulty);

CREATE TABLE question_crawl_runs (
	id VARCHAR(36) NOT NULL COMMENT '采集运行记录主键 ID',
	source_id VARCHAR(36) NOT NULL COMMENT '来源配置 ID',
	trigger_type VARCHAR(16) NOT NULL COMMENT '触发方式：SCHEDULED/MANUAL',
	status VARCHAR(16) NOT NULL COMMENT '状态：RUNNING/SUCCEEDED/PARTIAL/FAILED',
	scanned_count INTEGER NOT NULL COMMENT '扫描数，单位条',
	created_count INTEGER NOT NULL COMMENT '新增题数，单位道',
	duplicate_count INTEGER NOT NULL COMMENT '重复题数，单位道',
	failed_count INTEGER NOT NULL COMMENT '失败数，单位条',
	error_summary VARCHAR(1000) COMMENT '失败原因摘要',
	started_at DATETIME NOT NULL COMMENT '开始时间 UTC',
	finished_at DATETIME COMMENT '结束时间 UTC',
	PRIMARY KEY (id),
	FOREIGN KEY(source_id) REFERENCES question_sources (id)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='定时或人工触发的题库采集运行记录与计数' COLLATE utf8mb4_0900_bin;

UPDATE alembic_version SET version_num='h7c1e9f03526' WHERE version_num='g6b0e3d82415';
