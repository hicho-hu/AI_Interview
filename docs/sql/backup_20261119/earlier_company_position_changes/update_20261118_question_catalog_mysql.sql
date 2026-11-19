-- 2026-11-18 公司、岗位与题库关联增量 SQL：h7c1e9f03526 -> i8d2f0a14637。
-- 新增公司表、岗位表、题目公司/岗位关联表及公司来源索引；初始化7家公司与岗位分类。
-- 先停止API/Worker/Beat并备份；与alembic upgrade head二选一，执行一次。
-- 迁移后执行 python -m scripts.setup_question_catalog 补齐已有题目岗位关联并登记来源。
SET NAMES utf8mb4;

-- Running upgrade h7c1e9f03526 -> i8d2f0a14637

CREATE TABLE interview_companies (
    id VARCHAR(36) NOT NULL COMMENT '公司信息主键 ID',
    code VARCHAR(40) NOT NULL COMMENT '稳定公司编码，例如 ALIBABA/TENCENT/BYTEDANCE',
    name VARCHAR(100) NOT NULL COMMENT '公司展示名称，例如阿里巴巴、腾讯',
    full_name VARCHAR(200) NOT NULL COMMENT '公司或集团全称；用于题库展示，不表示法定主体认定',
    aliases_json JSON NOT NULL COMMENT '公司及品牌检索别名 JSON；品牌关系仅供检索',
    website_url VARCHAR(1000) NOT NULL COMMENT '公司官网 HTTPS 地址',
    logo_url VARCHAR(1000) COMMENT '公司标志图片 HTTPS 地址；未配置时为空',
    industry VARCHAR(100) NOT NULL COMMENT '公司业务领域展示分类',
    description TEXT NOT NULL COMMENT '公司简介，供前端公司题库页面展示',
    status VARCHAR(16) NOT NULL COMMENT '展示状态：ACTIVE=可展示，HIDDEN=隐藏',
    sort_order INTEGER NOT NULL COMMENT '前端展示排序值，数值越小越靠前',
    created_at DATETIME(6) NOT NULL COMMENT '创建时间 UTC，精度微秒',
    updated_at DATETIME(6) NOT NULL COMMENT '更新时间 UTC，精度微秒',
    PRIMARY KEY (id),
    UNIQUE (code),
    UNIQUE (name)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='公司基础信息与品牌别名；供公司题库和前端展示' COLLATE utf8mb4_0900_bin;

CREATE TABLE interview_positions (
    id VARCHAR(36) NOT NULL COMMENT '岗位分类主键 ID',
    code VARCHAR(40) NOT NULL COMMENT '稳定岗位编码，例如 JAVA_BACKEND/FRONTEND/AI_APPLICATION；GENERAL为通用沟通题',
    name VARCHAR(100) NOT NULL COMMENT '招聘岗位展示名称',
    family VARCHAR(32) NOT NULL COMMENT '岗位族：BACKEND/FRONTEND/TEST/AI/SRE/CPP/GENERAL',
    description VARCHAR(500) NOT NULL COMMENT '岗位分类说明与题目适用范围',
    status VARCHAR(16) NOT NULL COMMENT '岗位状态：ACTIVE=启用，HIDDEN=停用',
    sort_order INTEGER NOT NULL COMMENT '前端排序值，数值越小越靠前',
    created_at DATETIME(6) NOT NULL COMMENT '创建时间 UTC，精度微秒',
    updated_at DATETIME(6) NOT NULL COMMENT '更新时间 UTC，精度微秒',
    PRIMARY KEY (id),
    UNIQUE (code)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='招聘岗位分类；模拟面试按岗位关联先过滤技术题' COLLATE utf8mb4_0900_bin;

CREATE TABLE question_company_links (
    id VARCHAR(36) NOT NULL COMMENT '题目与公司的关联主键 ID',
    question_id VARCHAR(36) NOT NULL COMMENT '题目 ID，关联 question_items.id',
    company_id VARCHAR(36) NOT NULL COMMENT '公司 ID，关联 interview_companies.id',
    association_type VARCHAR(24) NOT NULL COMMENT '关联依据：PUBLIC_REPORT=公开面经自述，OFFICIAL=官方公开，UNVERIFIED=待核验',
    evidence_url VARCHAR(1500) NOT NULL COMMENT '公司关联证据原始链接；不是企业官方确认凭证',
    created_at DATETIME(6) NOT NULL COMMENT '创建时间 UTC，精度微秒',
    updated_at DATETIME(6) NOT NULL COMMENT '更新时间 UTC，精度微秒',
    PRIMARY KEY (id),
    CONSTRAINT ux_question_company_pair UNIQUE (question_id, company_id),
    FOREIGN KEY(question_id) REFERENCES question_items (id),
    FOREIGN KEY(company_id) REFERENCES interview_companies (id)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='题目与公司多对多关联及来源依据；不表示企业内部官方题库' COLLATE utf8mb4_0900_bin;

CREATE INDEX ix_question_company_company ON question_company_links (company_id, question_id);

CREATE TABLE question_source_entries (
    id VARCHAR(36) NOT NULL COMMENT '公司题库来源条目主键 ID',
    source_id VARCHAR(36) NOT NULL COMMENT '采集来源 ID，关联 question_sources.id',
    company_id VARCHAR(36) NOT NULL COMMENT '所属公司 ID，关联 interview_companies.id',
    question_id VARCHAR(36) COMMENT '已授权题目 ID，关联 question_items.id；仅来源索引时为空',
    title VARCHAR(500) NOT NULL COMMENT '原始页面或文件标题元数据；不保存受限题目正文',
    source_url VARCHAR(1500) NOT NULL COMMENT '原始资料、公开面经或文件的 HTTPS 链接',
    source_path VARCHAR(1000) NOT NULL COMMENT '仓库文件路径或公开页面唯一标识',
    source_revision VARCHAR(100) COMMENT 'Git提交或文件SHA；静态页面目录可为空',
    content_scope VARCHAR(24) NOT NULL COMMENT '保存范围：METADATA_ONLY=标题链接，QUESTION_TEXT=获准题目',
    license_type VARCHAR(100) NOT NULL COMMENT '该条目许可快照；UNKNOWN表示尚未取得明确授权',
    attribution VARCHAR(300) NOT NULL COMMENT '原始作者或资料整理者署名',
    fingerprint VARCHAR(64) NOT NULL COMMENT '来源、路径、公司和题目标识的SHA-256；保证重复采集幂等',
    created_at DATETIME(6) NOT NULL COMMENT '创建时间 UTC，精度微秒',
    updated_at DATETIME(6) NOT NULL COMMENT '更新时间 UTC，精度微秒',
    PRIMARY KEY (id),
    FOREIGN KEY(source_id) REFERENCES question_sources (id),
    FOREIGN KEY(company_id) REFERENCES interview_companies (id),
    FOREIGN KEY(question_id) REFERENCES question_items (id),
    UNIQUE (fingerprint)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='公司题库来源与授权范围索引；无授权来源只保存标题和链接' COLLATE utf8mb4_0900_bin;

CREATE INDEX ix_question_source_entries_company ON question_source_entries (company_id, content_scope);

CREATE TABLE question_position_links (
    id VARCHAR(36) NOT NULL COMMENT '题目岗位关联主键 ID',
    question_id VARCHAR(36) NOT NULL COMMENT '题目 ID，关联 question_items.id',
    position_id VARCHAR(36) NOT NULL COMMENT '适用岗位 ID，关联 interview_positions.id',
    created_at DATETIME(6) NOT NULL COMMENT '创建时间 UTC，精度微秒',
    PRIMARY KEY (id),
    CONSTRAINT ux_question_position_pair UNIQUE (question_id, position_id),
    FOREIGN KEY(question_id) REFERENCES question_items (id),
    FOREIGN KEY(position_id) REFERENCES interview_positions (id)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='题目适用岗位多对多关联；用于模拟面试强制过滤' COLLATE utf8mb4_0900_bin;

CREATE INDEX ix_question_position_position ON question_position_links (position_id, question_id);

INSERT INTO interview_companies (id, code, name, full_name, aliases_json, website_url, logo_url, industry, description, status, sort_order, created_at, updated_at) VALUES ('006467c4-fad6-57b5-8453-c497de0c2cdd', 'ALIBABA', '阿里巴巴', '阿里巴巴集团', '["阿里", "Alibaba"]', 'https://www.alibabagroup.com/', NULL, '电子商务与云计算', '公司资料与公开面经关联题目入口。', 'ACTIVE', 0, '2026-11-18 00:00:00', '2026-11-18 00:00:00');

INSERT INTO interview_companies (id, code, name, full_name, aliases_json, website_url, logo_url, industry, description, status, sort_order, created_at, updated_at) VALUES ('ffce7a87-dab4-5d94-a561-ebb50d9695ac', 'TENCENT', '腾讯', '腾讯', '["Tencent"]', 'https://www.tencent.com/zh-cn/', NULL, '互联网服务与科技', '公司资料与公开面经关联题目入口。', 'ACTIVE', 10, '2026-11-18 00:00:00', '2026-11-18 00:00:00');

INSERT INTO interview_companies (id, code, name, full_name, aliases_json, website_url, logo_url, industry, description, status, sort_order, created_at, updated_at) VALUES ('af73a35a-3835-5a4e-9ff9-70414fee97d5', 'BYTEDANCE', '字节跳动', '字节跳动', '["字节", "头条", "今日头条", "ByteDance"]', 'https://www.bytedance.com/', NULL, '互联网服务与科技', '公司资料与公开面经关联题目入口；头条为历史资料检索别名。', 'ACTIVE', 20, '2026-11-18 00:00:00', '2026-11-18 00:00:00');

INSERT INTO interview_companies (id, code, name, full_name, aliases_json, website_url, logo_url, industry, description, status, sort_order, created_at, updated_at) VALUES ('276c6af8-b64b-546a-8ace-57ba08a1fad9', 'BAIDU', '百度', '百度', '["Baidu"]', 'https://home.baidu.com/', NULL, '人工智能与互联网服务', '公司资料与公开面经关联题目入口。', 'ACTIVE', 30, '2026-11-18 00:00:00', '2026-11-18 00:00:00');

INSERT INTO interview_companies (id, code, name, full_name, aliases_json, website_url, logo_url, industry, description, status, sort_order, created_at, updated_at) VALUES ('dde9ac6c-ed98-5d10-b8a1-fd3546ddb7f5', 'JD', '京东', '京东集团', '["JD", "Jingdong"]', 'https://www.jd.com/', NULL, '零售与供应链科技', '公司资料与公开面经关联题目入口。', 'ACTIVE', 40, '2026-11-18 00:00:00', '2026-11-18 00:00:00');

INSERT INTO interview_companies (id, code, name, full_name, aliases_json, website_url, logo_url, industry, description, status, sort_order, created_at, updated_at) VALUES ('924f625a-0660-5280-9a1e-0118580c1021', 'HUAWEI', '华为', '华为', '["Huawei"]', 'https://www.huawei.com/cn/', NULL, '信息与通信技术', '公司资料与公开面经关联题目入口；OD等用工类型应以来源标注为准。', 'ACTIVE', 50, '2026-11-18 00:00:00', '2026-11-18 00:00:00');

INSERT INTO interview_companies (id, code, name, full_name, aliases_json, website_url, logo_url, industry, description, status, sort_order, created_at, updated_at) VALUES ('387511a9-7a39-53c0-a08c-c51732583f3a', 'MEITUAN', '美团', '美团', '["Meituan"]', 'https://www.meituan.com/', NULL, '生活服务与零售科技', '公司资料与公开面经关联题目入口。', 'ACTIVE', 60, '2026-11-18 00:00:00', '2026-11-18 00:00:00');

INSERT INTO interview_positions (id, code, name, family, description, status, sort_order, created_at, updated_at) VALUES ('7dec245e-91d0-5f74-8a12-db0379bda1d6', 'BACKEND_GENERAL', '通用后端开发', 'BACKEND', '不依赖特定编程语言的数据库、网络及分布式工程题', 'ACTIVE', 0, '2026-11-18 00:00:00', '2026-11-18 00:00:00');

INSERT INTO interview_positions (id, code, name, family, description, status, sort_order, created_at, updated_at) VALUES ('8dde78bf-424f-5074-9db7-cec505a44c4e', 'JAVA_BACKEND', 'Java 后端开发', 'BACKEND', 'Java/JVM/Spring及通用后端题', 'ACTIVE', 10, '2026-11-18 00:00:00', '2026-11-18 00:00:00');

INSERT INTO interview_positions (id, code, name, family, description, status, sort_order, created_at, updated_at) VALUES ('0e88af15-4e59-5aaa-84ef-558cf4d72734', 'PYTHON_BACKEND', 'Python 后端开发', 'BACKEND', 'Python/FastAPI/异步及通用后端题', 'ACTIVE', 20, '2026-11-18 00:00:00', '2026-11-18 00:00:00');

INSERT INTO interview_positions (id, code, name, family, description, status, sort_order, created_at, updated_at) VALUES ('f3fa9bba-ecc7-507a-81d5-540919153af6', 'GO_BACKEND', 'Go 后端开发', 'BACKEND', 'Go/并发及通用后端题', 'ACTIVE', 30, '2026-11-18 00:00:00', '2026-11-18 00:00:00');

INSERT INTO interview_positions (id, code, name, family, description, status, sort_order, created_at, updated_at) VALUES ('25059865-8a41-58c6-a2a4-2cddee554bc4', 'FRONTEND', '前端开发', 'FRONTEND', 'JavaScript/TypeScript/浏览器及前端框架', 'ACTIVE', 40, '2026-11-18 00:00:00', '2026-11-18 00:00:00');

INSERT INTO interview_positions (id, code, name, family, description, status, sort_order, created_at, updated_at) VALUES ('cbe28a09-6d23-5d8a-934e-389d00e0a2fe', 'TEST_ENGINEER', '测试工程师', 'TEST', '测试理论、自动化及质量保障', 'ACTIVE', 50, '2026-11-18 00:00:00', '2026-11-18 00:00:00');

INSERT INTO interview_positions (id, code, name, family, description, status, sort_order, created_at, updated_at) VALUES ('35eb4edf-3edf-5b61-b518-0c9cf33371ba', 'TEST_LEAD', '测试负责人', 'TEST', '测试架构、质量治理及团队管理', 'ACTIVE', 60, '2026-11-18 00:00:00', '2026-11-18 00:00:00');

INSERT INTO interview_positions (id, code, name, family, description, status, sort_order, created_at, updated_at) VALUES ('5c9b4112-90ed-5e5c-9b8b-4e4a209af670', 'AI_ALGORITHM', 'AI 算法工程师', 'AI', '机器学习、模型训练及算法评测', 'ACTIVE', 70, '2026-11-18 00:00:00', '2026-11-18 00:00:00');

INSERT INTO interview_positions (id, code, name, family, description, status, sort_order, created_at, updated_at) VALUES ('648ec5b0-f733-5032-a263-6fd8b76c7638', 'AI_APPLICATION', 'AI 应用工程师', 'AI', 'LLM/RAG/Agent及应用工程实践', 'ACTIVE', 80, '2026-11-18 00:00:00', '2026-11-18 00:00:00');

INSERT INTO interview_positions (id, code, name, family, description, status, sort_order, created_at, updated_at) VALUES ('df38f9b4-503f-5f1b-a715-8f5755730b3f', 'SRE', '运维 / SRE', 'SRE', '运维、可靠性、监控及基础设施', 'ACTIVE', 90, '2026-11-18 00:00:00', '2026-11-18 00:00:00');

INSERT INTO interview_positions (id, code, name, family, description, status, sort_order, created_at, updated_at) VALUES ('b970aef4-1e72-5951-a001-b3d3c5f2be82', 'CPP_ENGINEER', 'C / C++ 开发', 'CPP', 'C/C++、系统及内存管理', 'ACTIVE', 100, '2026-11-18 00:00:00', '2026-11-18 00:00:00');

INSERT INTO interview_positions (id, code, name, family, description, status, sort_order, created_at, updated_at) VALUES ('7e13e9d2-9fda-5221-8b66-e757a6e630ef', 'GENERAL', '通用沟通与项目经历', 'GENERAL', '跨岗位沟通、行为及项目经历题；不用于绕过技术题岗位过滤', 'ACTIVE', 110, '2026-11-18 00:00:00', '2026-11-18 00:00:00');

ALTER TABLE question_sources MODIFY source_type VARCHAR(16) NOT NULL COMMENT '来源类型：GITHUB=GitHub仓库，RSS=授权订阅，WEB=公开页面元数据目录';

UPDATE alembic_version SET version_num='i8d2f0a14637' WHERE alembic_version.version_num = 'h7c1e9f03526';
