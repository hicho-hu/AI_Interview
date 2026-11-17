"""Company directory and traceable question associations; revision i8d2f0a14637."""

import sqlalchemy as sa

from app.db.types import MYSQL_TABLE_OPTIONS, UTCDateTime

SOURCE_TYPE_COMMENT = "来源类型：GITHUB=GitHub仓库，RSS=授权订阅，WEB=公开页面元数据目录"


def define(metadata):
    companies = sa.Table(
        "interview_companies",
        metadata,
        sa.Column("id", sa.String(36), primary_key=True, comment="公司信息主键 ID"),
        sa.Column(
            "code",
            sa.String(40),
            nullable=False,
            unique=True,
            comment="稳定公司编码，例如 ALIBABA/TENCENT/BYTEDANCE",
        ),
        sa.Column(
            "name", sa.String(100), nullable=False, unique=True, comment="公司展示名称，例如阿里巴巴、腾讯"
        ),
        sa.Column(
            "full_name",
            sa.String(200),
            nullable=False,
            comment="公司或集团全称；用于题库展示，不表示法定主体认定",
        ),
        sa.Column(
            "aliases_json", sa.JSON(), nullable=False, comment="公司及品牌检索别名 JSON；品牌关系仅供检索"
        ),
        sa.Column("website_url", sa.String(1000), nullable=False, comment="公司官网 HTTPS 地址"),
        sa.Column("logo_url", sa.String(1000), comment="公司标志图片 HTTPS 地址；未配置时为空"),
        sa.Column("industry", sa.String(100), nullable=False, comment="公司业务领域展示分类"),
        sa.Column("description", sa.Text(), nullable=False, comment="公司简介，供前端公司题库页面展示"),
        sa.Column("status", sa.String(16), nullable=False, comment="展示状态：ACTIVE=可展示，HIDDEN=隐藏"),
        sa.Column("sort_order", sa.Integer(), nullable=False, comment="前端展示排序值，数值越小越靠前"),
        sa.Column("created_at", UTCDateTime(), nullable=False, comment="创建时间 UTC，精度微秒"),
        sa.Column("updated_at", UTCDateTime(), nullable=False, comment="更新时间 UTC，精度微秒"),
        comment="公司基础信息与品牌别名；供公司题库和前端展示",
        **MYSQL_TABLE_OPTIONS,
    )
    links = sa.Table(
        "question_company_links",
        metadata,
        sa.Column("id", sa.String(36), primary_key=True, comment="题目与公司的关联主键 ID"),
        sa.Column(
            "question_id",
            sa.String(36),
            sa.ForeignKey("question_items.id"),
            nullable=False,
            comment="题目 ID，关联 question_items.id",
        ),
        sa.Column(
            "company_id",
            sa.String(36),
            sa.ForeignKey("interview_companies.id"),
            nullable=False,
            comment="公司 ID，关联 interview_companies.id",
        ),
        sa.Column(
            "association_type",
            sa.String(24),
            nullable=False,
            comment="关联依据：PUBLIC_REPORT=公开面经自述，OFFICIAL=官方公开，UNVERIFIED=待核验",
        ),
        sa.Column(
            "evidence_url",
            sa.String(1500),
            nullable=False,
            comment="公司关联证据原始链接；不是企业官方确认凭证",
        ),
        sa.Column("created_at", UTCDateTime(), nullable=False, comment="创建时间 UTC，精度微秒"),
        sa.Column("updated_at", UTCDateTime(), nullable=False, comment="更新时间 UTC，精度微秒"),
        sa.UniqueConstraint("question_id", "company_id", name="ux_question_company_pair"),
        sa.Index("ix_question_company_company", "company_id", "question_id"),
        comment="题目与公司多对多关联及来源依据；不表示企业内部官方题库",
        **MYSQL_TABLE_OPTIONS,
    )
    entries = sa.Table(
        "question_source_entries",
        metadata,
        sa.Column("id", sa.String(36), primary_key=True, comment="公司题库来源条目主键 ID"),
        sa.Column(
            "source_id",
            sa.String(36),
            sa.ForeignKey("question_sources.id"),
            nullable=False,
            comment="采集来源 ID，关联 question_sources.id",
        ),
        sa.Column(
            "company_id",
            sa.String(36),
            sa.ForeignKey("interview_companies.id"),
            nullable=False,
            comment="所属公司 ID，关联 interview_companies.id",
        ),
        sa.Column(
            "question_id",
            sa.String(36),
            sa.ForeignKey("question_items.id"),
            comment="已授权题目 ID，关联 question_items.id；仅来源索引时为空",
        ),
        sa.Column(
            "title", sa.String(500), nullable=False, comment="原始页面或文件标题元数据；不保存受限题目正文"
        ),
        sa.Column(
            "source_url", sa.String(1500), nullable=False, comment="原始资料、公开面经或文件的 HTTPS 链接"
        ),
        sa.Column("source_path", sa.String(1000), nullable=False, comment="仓库文件路径或公开页面唯一标识"),
        sa.Column("source_revision", sa.String(100), comment="Git提交或文件SHA；静态页面目录可为空"),
        sa.Column(
            "content_scope",
            sa.String(24),
            nullable=False,
            comment="保存范围：METADATA_ONLY=标题链接，QUESTION_TEXT=获准题目",
        ),
        sa.Column(
            "license_type",
            sa.String(100),
            nullable=False,
            comment="该条目许可快照；UNKNOWN表示尚未取得明确授权",
        ),
        sa.Column("attribution", sa.String(300), nullable=False, comment="原始作者或资料整理者署名"),
        sa.Column(
            "fingerprint",
            sa.String(64),
            nullable=False,
            unique=True,
            comment="来源、路径、公司和题目标识的SHA-256；保证重复采集幂等",
        ),
        sa.Column("created_at", UTCDateTime(), nullable=False, comment="创建时间 UTC，精度微秒"),
        sa.Column("updated_at", UTCDateTime(), nullable=False, comment="更新时间 UTC，精度微秒"),
        sa.Index("ix_question_source_entries_company", "company_id", "content_scope"),
        comment="公司题库来源与授权范围索引；无授权来源只保存标题和链接",
        **MYSQL_TABLE_OPTIONS,
    )
    return companies, links, entries
