"""Export non-personal company/position mappings and this batch's review states as MySQL DML."""

import argparse
import json
from pathlib import Path

from sqlalchemy import select

from app.core.config import Settings
from app.db.models import Base
from app.db.repository import Database
from scripts.export_initial_data_sql import sql_string


def literal(value):
    if value is None:
        return "NULL"
    if isinstance(value, bool):
        return "1" if value else "0"
    if isinstance(value, (list, dict)):
        return sql_string(json.dumps(value, ensure_ascii=False, sort_keys=True))
    return sql_string(str(value))


def inserts(table, columns, rows):
    if not rows:
        return ""
    batches = []
    for index in range(0, len(rows), 100):
        values = [
            "(" + ", ".join(literal(row.get(column)) for column in columns) + ")"
            for row in rows[index : index + 100]
        ]
        batches.append(f"INSERT INTO {table} ({', '.join(columns)}) VALUES\n" + ",\n".join(values) + ";")
    return "\n\n".join(batches)


def snapshot(connection):
    tables = Base.metadata.tables
    sources, items = tables["question_sources"], tables["question_items"]
    companies = tables["interview_companies"]
    company_links, entries = tables["question_company_links"], tables["question_source_entries"]
    return {
        "sources": [
            dict(row)
            for row in connection.execute(select(sources).order_by(sources.c.source_url_hash)).mappings()
        ],
        "questions": [
            dict(row)
            for row in connection.execute(
                select(
                    items.c.normalized_hash,
                    items.c.position_codes_json,
                    items.c.job_families_json,
                    items.c.review_status,
                ).order_by(items.c.normalized_hash)
            ).mappings()
        ],
        "company_links": [
            dict(row)
            for row in connection.execute(
                select(
                    items.c.normalized_hash,
                    companies.c.code.label("company_code"),
                    company_links.c.association_type,
                    company_links.c.evidence_url,
                )
                .select_from(
                    company_links.join(items, items.c.id == company_links.c.question_id).join(
                        companies, companies.c.id == company_links.c.company_id
                    )
                )
                .order_by(items.c.normalized_hash, companies.c.code)
            ).mappings()
        ],
        "entries": [
            dict(row)
            for row in connection.execute(
                select(
                    sources.c.source_url_hash,
                    companies.c.code.label("company_code"),
                    items.c.normalized_hash,
                    entries.c.title,
                    entries.c.source_url,
                    entries.c.source_path,
                    entries.c.source_revision,
                    entries.c.content_scope,
                    entries.c.license_type,
                    entries.c.attribution,
                )
                .select_from(
                    entries.join(sources, sources.c.id == entries.c.source_id)
                    .join(companies, companies.c.id == entries.c.company_id)
                    .outerjoin(items, items.c.id == entries.c.question_id)
                )
                .order_by(
                    sources.c.source_url_hash,
                    companies.c.code,
                    entries.c.source_path,
                    items.c.normalized_hash,
                )
            ).mappings()
        ],
    }


def render(data):
    state_table, company_table, origin_table = (
        "_qb_20261118_state",
        "_qb_20261118_company",
        "_qb_20261118_origin",
    )
    sql = [
        f"""-- 天天AI面试：2026-11-18 公司/岗位关联与审核结果更新 SQL（MySQL 8.4）。
-- 适用版本：i8d2f0a14637；先执行 update_20261118_question_catalog_mysql.sql 或 Alembic 迁移。
-- 当前快照：{len(data["questions"])} 道题，{len(data["company_links"])} 条公司关联，{len(data["entries"])} 条来源索引，{len(data["sources"])} 个采集来源。
-- 用 normalized_hash、公司 code、岗位 code、来源 source_url_hash 匹配，兼容各环境不同的 UUID。
-- 不导出用户、管理员账号/密码、简历或音视频，也不新增question_items正文记录；仅包含关联哈希、公开来源标题及许可。
-- 不会新增缺失的题目正文；目标库先采集/导入对应题目，再执行本文件。
-- 仅替换本批匹配题目的岗位关系，保留目标库其他公司关联；审核只作用于当前获准商用的匹配题目。
-- 来源已存在时保留当前许可/商用权限/启停和增量游标，只同步显示信息及目录配置。
-- 不会把非商业或授权未知来源变更为允许商用；公司关联审核通过仍记录为公开面经关联。
-- 请先备份目标库并暂停采集/后台写入；在同一连接执行，不使用 mysql --force。
-- 可重复执行本批数据更新；以下持续表更新在一个事务内，临时表只在当前连接存在。
SET NAMES utf8mb4;
SET time_zone = '+00:00';
SELECT DATABASE() AS target_database, version_num FROM alembic_version;

CREATE TEMPORARY TABLE {state_table} (
    normalized_hash CHAR(64) NOT NULL PRIMARY KEY COMMENT '题目正文规范化SHA-256；仅匹配现有题目',
    position_codes_json JSON NOT NULL COMMENT '本批题目适用岗位编码JSON快照',
    job_families_json JSON NOT NULL COMMENT '本批题目岗位族JSON快照',
    review_status VARCHAR(16) NOT NULL COMMENT '题目内容审核状态快照：APPROVED/PENDING/REJECTED'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_bin COMMENT='本次题目岗位与审核状态临时快照';

CREATE TEMPORARY TABLE {company_table} (
    normalized_hash CHAR(64) NOT NULL COMMENT '关联题目的规范化SHA-256',
    company_code VARCHAR(40) NOT NULL COMMENT '公司稳定编码，关联interview_companies.code',
    association_type VARCHAR(24) NOT NULL COMMENT '公司关联依据：PUBLIC_REPORT/OFFICIAL/UNVERIFIED',
    evidence_url VARCHAR(1500) NOT NULL COMMENT '公司关联原始证据链接',
    PRIMARY KEY (normalized_hash, company_code)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_bin COMMENT='本次公司关联及审核结果临时快照';

CREATE TEMPORARY TABLE {origin_table} (
    source_url_hash CHAR(64) NOT NULL COMMENT '来源URL规范化SHA-256，关联question_sources.source_url_hash',
    company_code VARCHAR(40) NOT NULL COMMENT '公司稳定编码，关联interview_companies.code',
    normalized_hash CHAR(64) NULL COMMENT '获准题目规范化SHA-256；仅目录索引时为空',
    title VARCHAR(500) NOT NULL COMMENT '公开资料标题元数据',
    source_url VARCHAR(1500) NOT NULL COMMENT '原始公开资料链接',
    source_path VARCHAR(1000) NOT NULL COMMENT '仓库文件路径或目录标识',
    source_revision VARCHAR(100) NULL COMMENT '原始Git修订标识；目录可为空',
    content_scope VARCHAR(24) NOT NULL COMMENT '保存范围：METADATA_ONLY/QUESTION_TEXT',
    license_type VARCHAR(100) NOT NULL COMMENT '条目来源许可快照',
    attribution VARCHAR(300) NOT NULL COMMENT '原作者或整理者署名'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_bin COMMENT='本次公司来源索引临时快照';
"""
    ]
    sql.append(
        inserts(
            state_table,
            ("normalized_hash", "position_codes_json", "job_families_json", "review_status"),
            data["questions"],
        )
    )
    sql.append(
        inserts(
            company_table,
            ("normalized_hash", "company_code", "association_type", "evidence_url"),
            data["company_links"],
        )
    )
    entry_columns = (
        "source_url_hash",
        "company_code",
        "normalized_hash",
        "title",
        "source_url",
        "source_path",
        "source_revision",
        "content_scope",
        "license_type",
        "attribution",
    )
    sql.append(inserts(origin_table, entry_columns, data["entries"]))
    sql.append("START TRANSACTION;\n\n-- 1. 登记采集来源；已存在来源保留其授权配置和增量进度。")
    source_columns = (
        "name",
        "author_name",
        "source_type",
        "source_url",
        "source_url_hash",
        "owner",
        "repo",
        "branch",
        "include_json",
        "permission_status",
        "license_type",
        "commercial_allowed",
        "attribution_required",
        "enabled",
    )
    for source in data["sources"]:
        sql.append(
            "INSERT INTO question_sources (id, "
            + ", ".join(source_columns)
            + ", cursor_json, created_at, updated_at)\n"
            + "VALUES (UUID(), "
            + ", ".join(literal(source[column]) for column in source_columns)
            + ", JSON_OBJECT(), UTC_TIMESTAMP(6), UTC_TIMESTAMP(6))\n"
            + "ON DUPLICATE KEY UPDATE name=VALUES(name), author_name=VALUES(author_name), branch=VALUES(branch), include_json=VALUES(include_json), updated_at=UTC_TIMESTAMP(6);"
        )
    sql.append(f"""-- 2. 用本批快照替换匹配题目的岗位关联，其他题目不受影响。
DELETE l FROM question_position_links l
JOIN question_items q ON q.id=l.question_id
JOIN {state_table} t ON t.normalized_hash=q.normalized_hash;

INSERT INTO question_position_links (id, question_id, position_id, created_at)
SELECT UUID(), q.id, p.id, UTC_TIMESTAMP(6)
FROM question_items q
JOIN {state_table} t ON t.normalized_hash=q.normalized_hash
JOIN JSON_TABLE(t.position_codes_json, '$[*]' COLUMNS(position_code VARCHAR(40) PATH '$')) codes ON TRUE
JOIN interview_positions p ON p.code=codes.position_code;

UPDATE question_items q
JOIN {state_table} t ON t.normalized_hash=q.normalized_hash
SET q.position_codes_json=t.position_codes_json, q.job_families_json=t.job_families_json, q.updated_at=UTC_TIMESTAMP(6);

-- 3. 合并公司关联及审核结果，保留证据链接。
INSERT INTO question_company_links (id, question_id, company_id, association_type, evidence_url, created_at, updated_at)
SELECT UUID(), q.id, c.id, t.association_type, t.evidence_url, UTC_TIMESTAMP(6), UTC_TIMESTAMP(6)
FROM {company_table} t
JOIN question_items q ON q.normalized_hash=t.normalized_hash
JOIN interview_companies c ON c.code=t.company_code
ON DUPLICATE KEY UPDATE association_type=VALUES(association_type), evidence_url=VALUES(evidence_url), updated_at=UTC_TIMESTAMP(6);

UPDATE question_items q
JOIN {state_table} t ON t.normalized_hash=q.normalized_hash
SET q.company_labels_json=COALESCE((
    SELECT JSON_ARRAYAGG(c.name)
    FROM question_company_links l JOIN interview_companies c ON c.id=l.company_id
    WHERE l.question_id=q.id
), JSON_ARRAY()), q.updated_at=UTC_TIMESTAMP(6);

-- 4. 仅恢复本批获准题目的内容审核状态，不放宽来源许可。
UPDATE question_items q
JOIN {state_table} t ON t.normalized_hash=q.normalized_hash
JOIN question_sources s ON s.id=q.source_id
SET q.review_status=t.review_status, q.status='ACTIVE', q.updated_at=UTC_TIMESTAMP(6)
WHERE q.commercial_allowed=1 AND s.commercial_allowed=1
  AND s.permission_status IN ('AUTHORIZED', 'OPEN_LICENSE')
  AND q.status IN ('ACTIVE', 'REJECTED');

-- 5. 保存来源条目；跨环境重新计算唯一指纹，重复执行不会重复入库。
INSERT INTO question_source_entries (
    id, source_id, company_id, question_id, title, source_url, source_path,
    source_revision, content_scope, license_type, attribution, fingerprint, created_at, updated_at
)
SELECT UUID(), s.id, c.id, q.id, t.title, t.source_url, t.source_path,
       t.source_revision, t.content_scope, t.license_type, t.attribution,
       SHA2(CONCAT(s.id, '|', t.source_path, '|', c.id, '|', COALESCE(q.id, '')), 256),
       UTC_TIMESTAMP(6), UTC_TIMESTAMP(6)
FROM {origin_table} t
JOIN question_sources s ON s.source_url_hash=t.source_url_hash
JOIN interview_companies c ON c.code=t.company_code
LEFT JOIN question_items q ON q.normalized_hash=t.normalized_hash
WHERE t.normalized_hash IS NULL OR q.id IS NOT NULL
ON DUPLICATE KEY UPDATE question_id=VALUES(question_id), title=VALUES(title), source_url=VALUES(source_url),
    source_revision=VALUES(source_revision), content_scope=VALUES(content_scope), license_type=VALUES(license_type),
    attribution=VALUES(attribution), updated_at=UTC_TIMESTAMP(6);

COMMIT;

-- 执行后核对：本地完整题库应匹配{len(data["questions"])}道，缺失数0；其他环境缺题时先补采集。
SELECT COUNT(*) AS matched_questions FROM question_items q JOIN {state_table} t ON t.normalized_hash=q.normalized_hash;
SELECT COUNT(*) AS missing_snapshot_questions FROM {state_table} t LEFT JOIN question_items q ON q.normalized_hash=t.normalized_hash WHERE q.id IS NULL;
SELECT q.review_status, COUNT(*) AS question_count FROM question_items q JOIN {state_table} t ON t.normalized_hash=q.normalized_hash GROUP BY q.review_status;
SELECT COUNT(*) AS matched_questions_without_positions FROM question_items q JOIN {state_table} t ON t.normalized_hash=q.normalized_hash WHERE NOT EXISTS (SELECT 1 FROM question_position_links l WHERE l.question_id=q.id);

DROP TEMPORARY TABLE {origin_table};
DROP TEMPORARY TABLE {company_table};
DROP TEMPORARY TABLE {state_table};""")
    return "\n\n".join(sql).rstrip() + "\n"


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--output", type=Path, default=Path("docs/sql/update_20261118_question_catalog_data_mysql.sql")
    )
    args = parser.parse_args()
    database = Database(Settings())
    try:
        with database.engine.connect() as connection:
            data = snapshot(connection)
    finally:
        database.engine.dispose()
    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_text(render(data))
    print(
        json.dumps(
            {
                "file": str(args.output),
                "questions": len(data["questions"]),
                "company_links": len(data["company_links"]),
                "source_entries": len(data["entries"]),
                "sources": len(data["sources"]),
            },
            ensure_ascii=False,
        )
    )


if __name__ == "__main__":
    main()
