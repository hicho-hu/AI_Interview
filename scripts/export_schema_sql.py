"""Print reproducible MySQL bootstrap and existing-schema COMMENT SQL (no database writes)."""

import argparse
import io
import json
from pathlib import Path

from alembic.config import Config
from alembic.script import ScriptDirectory
from sqlalchemy import MetaData, String, literal
from sqlalchemy.dialects import mysql
from sqlalchemy.schema import AddConstraint, CreateIndex, CreateTable

from alembic import command
from app.db.models import Base
from app.db.question_bank_schema_v1 import define as define_question_bank
from app.db.question_catalog_data_v1 import company_rows, position_rows
from app.db.question_practice_schema_v1 import default_rules
from app.db.schema_docs_v1 import baseline_table, comment_alter_statements
from app.db.sms_schema_v1 import channel_seed
from app.db.user_uid_schema_v1 import seed_statement

ROOT = Path(__file__).resolve().parents[1]
COMMENTS_BASE = "f4c8a1d2e903"
COMMENTS_HEAD = "3b9e7c2a4106"


def normalize_sql(value):
    return "\n".join(line.rstrip() for line in value.splitlines()).rstrip() + "\n"


def render_bootstrap_sql():
    statements = []
    dialect = mysql.dialect()

    def collect(statement):
        rendered = str(statement.compile(dialect=dialect)).strip()
        statements.append("\n".join(line.expandtabs(4).rstrip() for line in rendered.splitlines()) + ";")

    collect(CreateTable(baseline_table("alembic_version")))
    for table in Base.metadata.sorted_tables:
        collect(
            CreateTable(
                table,
                include_foreign_key_constraints=[
                    fk for fk in table.foreign_key_constraints if not fk.use_alter
                ],
            )
        )
        for index in sorted(table.indexes, key=lambda item: item.name):
            collect(CreateIndex(index))
    deferred = [
        fk for table in Base.metadata.tables.values() for fk in table.foreign_key_constraints if fk.use_alter
    ]
    for constraint in sorted(deferred, key=lambda item: item.name):
        collect(AddConstraint(constraint))
    for name, rows in (("interview_companies", company_rows()), ("interview_positions", position_rows()), ("question_practice_rules", [default_rules()]), ("sms_channels", [channel_seed()])):
        for row in rows:
            values = {
                key: literal(json.dumps(value, ensure_ascii=False), String())
                if isinstance(value, (list, dict))
                else value
                for key, value in row.items()
            }
            statements.append(
                str(
                    Base.metadata.tables[name]
                    .insert()
                    .values(**values)
                    .compile(dialect=dialect, compile_kwargs={"literal_binds": True})
                )
                + ";"
            )
    head = ScriptDirectory.from_config(Config(str(ROOT / "alembic.ini"))).get_current_head()
    statements.append(seed_statement() + ";")
    statements.append(f"INSERT INTO alembic_version (version_num) VALUES ('{head}');")
    header = f"""-- 天天AI面试服务：MySQL 8.4 全新建库 SQL（含中文表注释和全部字段注释）
-- 当前结构对应 Alembic 版本 {head}，包含 {len(Base.metadata.tables)} 张业务表和 1 张迁移版本表。
-- 仅在空数据库中执行；已有数据库请使用 alembic upgrade head；不要直接执行本建库 SQL。
-- 不包含业务数据或凭证；ID、状态及时间等 ORM 客户端默认值由应用写入。
-- 示例：mysql --default-character-set=utf8mb4 -h 127.0.0.1 -u root AI_Interview < docs/sql/ai_interview_mysql.sql
-- 本文件由 scripts/export_schema_sql.py 生成；MySQL DDL 会隐式提交。
"""
    return header + "\nSET NAMES utf8mb4;\n\n" + "\n\n".join(statements) + "\n"


def render_user_uids_sql():
    output = io.StringIO()
    config = Config(str(ROOT / "alembic.ini"), output_buffer=output)
    config.attributes["database_url"] = "mysql+pymysql://placeholder:placeholder@localhost/placeholder"
    command.upgrade(config, "e913c5ab7d20:f5a9d2c71304", sql=True)
    return normalize_sql(
        "-- 公开用户数字UID增量迁移：e913c5ab7d20 -> f5a9d2c71304。\n"
        "-- 停止 API / Worker / Beat 后执行；MySQL DDL 会隐式提交。\n"
        "-- 已有用户按 created_at、id 分配10000000起的UID；保留原主键、外键、令牌和文件路径。\n"
        "-- 与 alembic upgrade head 选择一种；执行一次，不用于已有UID结构。\n"
        "SET NAMES utf8mb4;\n\n" + output.getvalue()
    )


def render_numeric_user_keys_sql():
    output = io.StringIO()
    config = Config(str(ROOT / "alembic.ini"), output_buffer=output)
    config.attributes["database_url"] = "mysql+pymysql://placeholder:placeholder@localhost/placeholder"
    command.upgrade(config, "f5a9d2c71304:g6b0e3d82415", sql=True)
    return normalize_sql(
        "-- 用户主键及20处用户外键改为BIGINT：f5a9d2c71304 -> g6b0e3d82415。\n"
        "-- 必须先停止 API / Worker / Beat 并备份数据库；MySQL DDL 会隐式提交。\n"
        "-- users.id沿用已分配的uid，旧UUID仅保存在user_id_aliases兼容映射中。\n"
        "-- 原文件路径及加密内容保持不变；捕获并恢复现有外键名称及删除/更新规则。\n"
        "-- 与 alembic upgrade head 选择一种；执行一次，勿用于已迁移结构。\n"
        "SET NAMES utf8mb4;\n\n" + output.getvalue()
    )


def render_question_bank_sql():
    """Render the additive DDL for the governed question-bank tables."""
    statements = []
    dialect = mysql.dialect()
    metadata = MetaData()
    define_question_bank(metadata)
    for name in ("question_sources", "question_items", "question_crawl_runs"):
        table = metadata.tables[name]
        statements.append(str(CreateTable(table).compile(dialect=dialect)).strip() + ";")
        for index in sorted(table.indexes, key=lambda item: item.name):
            statements.append(str(CreateIndex(index).compile(dialect=dialect)).strip() + ";")
    statements.append(
        "UPDATE alembic_version SET version_num='h7c1e9f03526' WHERE version_num='g6b0e3d82415';"
    )
    return normalize_sql(
        "-- 合规面试题库增量 SQL：g6b0e3d82415 -> h7c1e9f03526。\n"
        "-- 仅新增来源、题目和采集运行表；执行前停止 API / Worker / Beat。\n"
        "-- 与 alembic upgrade head 选择一种执行；MySQL DDL 会隐式提交。\n"
        "-- 题目需许可登记且人工审核通过后才会进入候选人面试。\n"
        "SET NAMES utf8mb4;\n\n" + "\n\n".join(statements) + "\n"
    )


def render_comments_sql(connection=None):
    statements = comment_alter_statements(connection)
    statements.append(
        f"UPDATE alembic_version SET version_num='{COMMENTS_HEAD}' WHERE version_num='{COMMENTS_BASE}';"
    )
    header = f"""-- 天天AI面试服务：现有数据库字段/表注释增量更新 SQL
-- 适用结构：Alembic {COMMENTS_BASE}；执行后登记为 {COMMENTS_HEAD}。
-- 仅修改 COMMENT，不删除表、不改变业务记录，不改字段类型、可空性、默认值、索引或外键。
-- MODIFY COLUMN 需要完整字段定义，本文件保留原结构定义；不会使用业务数据 UPDATE。
-- 最后一条 UPDATE 仅同步 Alembic 迁移版本标记；同版本可重复执行。
-- 示例：mysql --default-character-set=utf8mb4 -h 127.0.0.1 -u root AI_Interview < docs/sql/update_ai_interview_mysql_comments.sql
-- 若额外自定义过字段类型/默认值，使用 alembic upgrade head（自动反射保留），或 --live-schema 重新生成。
-- 与 alembic upgrade head 选择一种执行；MySQL DDL 隐式提交，不保证整份脚本可整体回滚。
"""
    return header + "\nSET NAMES utf8mb4;\n\n" + "\n\n".join(statements) + "\n"


def render_question_catalog_sql():
    output = io.StringIO()
    config = Config(str(ROOT / "alembic.ini"), output_buffer=output)
    config.attributes["database_url"] = "mysql+pymysql://placeholder:placeholder@localhost/placeholder"
    command.upgrade(config, "h7c1e9f03526:i8d2f0a14637", sql=True)
    return normalize_sql(
        "-- 2026-11-18 公司、岗位与题库关联增量 SQL：h7c1e9f03526 -> i8d2f0a14637。\n"
        "-- 新增公司表、岗位表、题目公司/岗位关联表及公司来源索引；初始化7家公司与岗位分类。\n"
        "-- 先停止API/Worker/Beat并备份；与alembic upgrade head二选一，执行一次。\n"
        "-- 迁移后执行 python -m scripts.setup_question_catalog 补齐已有题目岗位关联并登记来源。\n"
        "SET NAMES utf8mb4;\n\n" + output.getvalue()
    )


def render_question_practice_sql():
    output = io.StringIO()
    config = Config(str(ROOT / "alembic.ini"), output_buffer=output)
    config.attributes["database_url"] = "mysql+pymysql://placeholder:placeholder@localhost/placeholder"
    command.upgrade(config, "i8d2f0a14637:j9e3a1b25748", sql=True)
    return normalize_sql(
        "-- 2026-11-18 真题实操与VIP权益增量 SQL：i8d2f0a14637 -> j9e3a1b25748。\n"
        "-- 新增实操会话、规则、解锁与奖励、会员发放表；商品增加VIP天数，媒体关联实操会话。\n"
        "-- 默认非VIP解锁3题、完成有效模拟面试奖励1次、单题最多3轮；均可由管台配置。\n"
        "-- 先停止API/Worker/Beat并备份；与alembic upgrade head二选一，执行一次。\n"
        "SET NAMES utf8mb4;\n\n" + output.getvalue()
    )


def render_practice_reports_feedback_sql():
    output = io.StringIO()
    config = Config(str(ROOT / "alembic.ini"), output_buffer=output)
    config.attributes["database_url"] = "mysql+pymysql://placeholder:placeholder@localhost/placeholder"
    command.upgrade(config, "j9e3a1b25748:k0f4b2c36859", sql=True)
    return normalize_sql(
        "-- 2026-11-18 真题复盘后台任务与五星体验评价：j9e3a1b25748 -> k0f4b2c36859。\n"
        "-- 新增体验评价表与实操复盘任务关联，既有回答和报告保留。\n"
        "-- 执行前停止API/Worker/Beat并备份；与alembic upgrade head二选一，执行一次。\n"
        "SET NAMES utf8mb4;\n\n" + output.getvalue()
    )


def render_question_collection_sql():
    output = io.StringIO()
    config = Config(str(ROOT / "alembic.ini"), output_buffer=output)
    config.attributes["database_url"] = "mysql+pymysql://placeholder:placeholder@localhost/placeholder"
    command.upgrade(config, "k0f4b2c36859:l1a5c3d47960", sql=True)
    return normalize_sql("-- 2026-11-18 中文大厂题五分钟采集计划：k0f4b2c36859 -> l1a5c3d47960。\n"
        "-- 新增持久化目标、进度及租约；题目来源、正文及人工审核规则不变。\n"
        "-- 与Alembic升级二选一；配置启用使用python -m scripts.collect_questions start。\n"
        "SET NAMES utf8mb4;\n\n" + output.getvalue())


def render_question_sync_sql():
    output = io.StringIO()
    config = Config(str(ROOT / "alembic.ini"), output_buffer=output)
    config.attributes["database_url"] = "mysql+pymysql://placeholder:placeholder@localhost/placeholder"
    command.upgrade(config,"l1a5c3d47960:m2b6d4e58a71",sql=True)
    return normalize_sql("-- 题库本地入库后增量同步云端：l1a5c3d47960 -> m2b6d4e58a71。\n"
        "-- 新增本地目标/确认/发送批次，以及云端回执/人工修改保护基线，共5表。\n"
        "-- 本地与云端都执行此迁移；不修改既有题库或用户数据，不含同步密钥。\n"
        "-- 与Alembic upgrade head二选一；MySQL DDL隐式提交，先备份。\n"
        "SET NAMES utf8mb4;\n\n"+output.getvalue())


def render_product_eligibility_sql():
    output = io.StringIO()
    config = Config(str(ROOT / "alembic.ini"), output_buffer=output)
    config.attributes["database_url"] = "mysql+pymysql://placeholder:placeholder@localhost/placeholder"
    command.upgrade(config, "m2b6d4e58a71:n3c7e5f69b82", sql=True)
    return normalize_sql("-- 2026-12-06 新手礼包首单资格：m2b6d4e58a71 -> n3c7e5f69b82。\n"
        "-- 商品新增仅限新用户标记及注册可购天数；默认7天，退款不恢复首单资格。\n"
        "-- 补标历史T_3和启航类STARTER商品，不改价格、已付订单或用户余额。\n"
        "-- 与Alembic upgrade head二选一；MySQL DDL隐式提交，执行前备份。\n"
        "SET NAMES utf8mb4;\n\n" + output.getvalue())


def render_sms_sql():
    output = io.StringIO()
    config = Config(str(ROOT / "alembic.ini"), output_buffer=output)
    config.attributes["database_url"] = "mysql+pymysql://placeholder:placeholder@localhost/placeholder"
    command.upgrade(config, "n3c7e5f69b82:o4d8f607ac93", sql=True)
    return normalize_sql("-- 2026-12-13 短信模板管理与手机号账号：n3c7e5f69b82 -> o4d8f607ac93。\n"
        "-- 新增3个短信表及3个已验证手机号字段；历史联系号码不会自动成为登录身份。\n"
        "-- 默认关闭短信，部署后由管台同步审核通过的模板并开启。\n"
        "-- 与Alembic upgrade head二选一；不包含AccessKey、Secret或用户资料。\n"
        "SET NAMES utf8mb4;\n\n" + output.getvalue())


def render_feedback_sql():
    output = io.StringIO()
    config = Config(str(ROOT / "alembic.ini"), output_buffer=output)
    config.attributes["database_url"] = "mysql+pymysql://placeholder:placeholder@localhost/placeholder"
    command.upgrade(config, "o4d8f607ac93:p5e9a718bd04", sql=True)
    return normalize_sql("-- 2026-12-13 问题反馈中心：o4d8f607ac93 -> p5e9a718bd04。\n"
        "-- 复用feedback表，允许匿名，新增页面路径、幂等及IP散列；更新类目和状态注释，保留历史反馈。\n"
        "-- 与Alembic upgrade head二选一；不含用户反馈内容或密钥。\nSET NAMES utf8mb4;\n\n" + output.getvalue())


def render_wechat_sql():
    output = io.StringIO()
    config = Config(str(ROOT / "alembic.ini"), output_buffer=output)
    config.attributes["database_url"] = "mysql+pymysql://placeholder:placeholder@localhost/placeholder"
    command.upgrade(config, "p5e9a718bd04:q6fa829ce15", sql=True)
    return normalize_sql("-- 2026-12-15 微信身份与手机号统一账号：p5e9a718bd04 -> q6fa829ce15。\n"
        "-- 新增微信身份及短期登录请求表，短信挑战增加场景HMAC；不导入或合并用户业务数据。\n"
        "-- 新微信身份必须验证手机号后注册或关联已有手机号账号；注册奖励只发一次。\n"
        "-- 与Alembic upgrade head二选一；MySQL DDL隐式提交，执行前备份。\n"
        "SET NAMES utf8mb4;\n\n" + output.getvalue())


def render_wechat_pay_sql():
    output = io.StringIO()
    config = Config(str(ROOT / "alembic.ini"), output_buffer=output)
    config.attributes["database_url"] = "mysql+pymysql://placeholder:placeholder@localhost/placeholder"
    command.upgrade(config, "q6fa829ce15:r7bc630ea21", sql=True)
    return normalize_sql("-- 2026-12-22 微信支付：q6fa829ce15 -> r7bc630ea21。\n"
        "-- 新增支付幂等上下文；无商户私钥、API v3密钥或用户业务数据。\n"
        "-- 与Alembic upgrade head二选一；MySQL DDL隐式提交，执行前备份。\nSET NAMES utf8mb4;\n\n" + output.getvalue())


def render_sharing_sql():
    output = io.StringIO()
    config = Config(str(ROOT / "alembic.ini"), output_buffer=output)
    config.attributes["database_url"] = "mysql+pymysql://placeholder:placeholder@localhost/placeholder"
    command.upgrade(config, "r7bc630ea21:s8cd741fb32", sql=True)
    return normalize_sql("-- 2026-12-24 小程序六类分享与转化：r7bc630ea21 -> s8cd741fb32。\n"
        "-- 新增分享快照、独立访问、转化、挑战会话、好友建议五表；全部含中文注释。\n"
        "-- 不含用户数据或密钥。与Alembic upgrade head二选一；执行前备份。\nSET NAMES utf8mb4;\n\n" + output.getvalue())


def render_realtime_sql():
    output = io.StringIO()
    config = Config(str(ROOT / "alembic.ini"), output_buffer=output)
    config.attributes["database_url"] = "mysql+pymysql://placeholder:placeholder@localhost/placeholder"
    command.upgrade(config, "s8cd741fb32:t9de852ac43", sql=True)
    return normalize_sql("-- 2026-12-25 实时面试质量指标：s8cd741fb32 -> t9de852ac43。\n"
        "-- 新增无内容的延迟与异常采样表；含中文注释，不存储音视频、回答或密钥。\n"
        "-- 与Alembic upgrade head二选一；执行前备份。\nSET NAMES utf8mb4;\n\n" + output.getvalue())


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--kind",
        choices=[
            "bootstrap",
            "comments",
            "user-uids",
            "numeric-user-keys",
            "question-bank",
            "question-catalog",
            "question-practice",
            "practice-reports-feedback",
            "question-collection",
            "question-sync",
            "product-eligibility",
            "sms-accounts",
            "feedback-center",
            "wechat-accounts",
            "wechat-pay",
            "mini-sharing",
            "realtime-interview",
        ],
        default="bootstrap",
    )
    parser.add_argument("--json", action="store_true", help="Print all artifacts as one JSON object")
    parser.add_argument(
        "--live-schema", action="store_true", help="Read .env database definitions without updating it"
    )
    args = parser.parse_args()
    if args.live_schema:
        from app.core.config import Settings
        from app.db.repository import Database

        db = Database(Settings())
        try:
            with db.engine.connect() as connection:
                comments = render_comments_sql(connection)
        finally:
            db.engine.dispose()
    else:
        comments = render_comments_sql()
    artifacts = {
        "bootstrap": render_bootstrap_sql(),
        "comments": comments,
        "user-uids": render_user_uids_sql(),
        "numeric-user-keys": render_numeric_user_keys_sql(),
        "question-bank": render_question_bank_sql(),
        "question-catalog": render_question_catalog_sql(),
        "question-practice": render_question_practice_sql(),
        "practice-reports-feedback": render_practice_reports_feedback_sql(),
        "question-collection": render_question_collection_sql(),
        "question-sync": render_question_sync_sql(),
        "product-eligibility": render_product_eligibility_sql(),
        "sms-accounts": render_sms_sql(),
        "feedback-center": render_feedback_sql(),
        "wechat-accounts": render_wechat_sql(),
        "wechat-pay": render_wechat_pay_sql(),
        "mini-sharing": render_sharing_sql(),
        "realtime-interview": render_realtime_sql(),
    }
    print(
        json.dumps(artifacts, ensure_ascii=False) if args.json else artifacts[args.kind],
        end="\n" if args.json else "",
    )


if __name__ == "__main__":
    main()
