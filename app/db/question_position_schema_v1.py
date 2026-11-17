"""Position taxonomy and question associations; revision i8d2f0a14637."""

import sqlalchemy as sa

from app.db.types import MYSQL_TABLE_OPTIONS, UTCDateTime


def define(metadata):
    positions = sa.Table(
        "interview_positions",
        metadata,
        sa.Column("id", sa.String(36), primary_key=True, comment="岗位分类主键 ID"),
        sa.Column(
            "code",
            sa.String(40),
            nullable=False,
            unique=True,
            comment="稳定岗位编码，例如 JAVA_BACKEND/FRONTEND/AI_APPLICATION；GENERAL为通用沟通题",
        ),
        sa.Column("name", sa.String(100), nullable=False, comment="招聘岗位展示名称"),
        sa.Column(
            "family",
            sa.String(32),
            nullable=False,
            comment="岗位族：BACKEND/FRONTEND/TEST/AI/SRE/CPP/GENERAL",
        ),
        sa.Column("description", sa.String(500), nullable=False, comment="岗位分类说明与题目适用范围"),
        sa.Column("status", sa.String(16), nullable=False, comment="岗位状态：ACTIVE=启用，HIDDEN=停用"),
        sa.Column("sort_order", sa.Integer(), nullable=False, comment="前端排序值，数值越小越靠前"),
        sa.Column("created_at", UTCDateTime(), nullable=False, comment="创建时间 UTC，精度微秒"),
        sa.Column("updated_at", UTCDateTime(), nullable=False, comment="更新时间 UTC，精度微秒"),
        comment="招聘岗位分类；模拟面试按岗位关联先过滤技术题",
        **MYSQL_TABLE_OPTIONS,
    )
    links = sa.Table(
        "question_position_links",
        metadata,
        sa.Column("id", sa.String(36), primary_key=True, comment="题目岗位关联主键 ID"),
        sa.Column(
            "question_id",
            sa.String(36),
            sa.ForeignKey("question_items.id"),
            nullable=False,
            comment="题目 ID，关联 question_items.id",
        ),
        sa.Column(
            "position_id",
            sa.String(36),
            sa.ForeignKey("interview_positions.id"),
            nullable=False,
            comment="适用岗位 ID，关联 interview_positions.id",
        ),
        sa.Column("created_at", UTCDateTime(), nullable=False, comment="创建时间 UTC，精度微秒"),
        sa.UniqueConstraint("question_id", "position_id", name="ux_question_position_pair"),
        sa.Index("ix_question_position_position", "position_id", "question_id"),
        comment="题目适用岗位多对多关联；用于模拟面试强制过滤",
        **MYSQL_TABLE_OPTIONS,
    )
    return positions, links
