"""Export reviewed public channel data without accounts, credentials or user content."""

from pathlib import Path

from sqlalchemy import select

from app.db.models import Base
from scripts.export_question_catalog_data_sql import literal


def export_channels(db, source_ids, output):
    sources, items, origins, companies = [Base.metadata.tables[name] for name in
        ("question_sources", "question_items", "question_source_entries", "interview_companies")]
    rows = [dict(row) for row in db.execute(select(sources).where(sources.c.id.in_(source_ids))).mappings()]
    sql = ["-- 多渠道公开索引与78道通用测试题快照；适用 l1a5c3d47960，非结构迁移。",
           "-- 仅含公开来源和已批准开源试题，无用户、管理员、密钥、简历及音视频。",
           "-- 通用测试题没有公司依据，保持公司关联为空，不计入5001道大厂真题目标。",
           "-- 已有来源保留许可和采集游标；已存在题目保留人工审核、状态及内容。",
           "SET NAMES utf8mb4;", "START TRANSACTION;"]
    for source in rows:
        values = {k:v for k,v in source.items() if k not in
                  {"last_crawl_at", "last_crawl_status", "last_error", "cursor_json"}}
        values["cursor_json"] = {}
        sql.append("INSERT IGNORE INTO question_sources (`" + "`,`".join(values) + "`) VALUES ("
                   + ",".join(literal(v) for v in values.values()) + ");")
        sql.append("UPDATE question_sources SET include_json="+literal(source["include_json"])
                   +",updated_at=UTC_TIMESTAMP(6) WHERE source_url_hash="+literal(source["source_url_hash"])+";")
        questions = [dict(row) for row in db.execute(select(items).where(items.c.source_id == source["id"],
                     items.c.status == "ACTIVE", items.c.review_status == "APPROVED")).mappings()]
        for question in questions:
            values = {k:v for k,v in question.items() if k != "source_id"}
            sql.append("INSERT IGNORE INTO question_items (`"+"`,`".join(values)+"`,source_id) SELECT "
                       +",".join(literal(v) for v in values.values())+",s.id FROM question_sources s WHERE "
                       +"s.source_url_hash="+literal(source["source_url_hash"])
                       +" AND s.commercial_allowed=1 AND s.permission_status IN ('OPEN_LICENSE','AUTHORIZED');")
            for code in question["position_codes_json"]:
                sql.append("INSERT IGNORE INTO question_position_links (id,question_id,position_id,created_at) "
                    +"SELECT UUID(),q.id,p.id,UTC_TIMESTAMP(6) FROM question_items q JOIN interview_positions p "
                    +"ON p.code="+literal(code)+" WHERE q.normalized_hash="+literal(question["normalized_hash"])+";")
        for origin in db.execute(select(origins, companies.c.code.label("company_code")).join(companies,
                companies.c.id == origins.c.company_id).where(origins.c.source_id == source["id"],
                origins.c.question_id.is_(None))).mappings():
            columns = ("title", "source_url", "source_path", "source_revision", "content_scope", "license_type", "attribution")
            sql.append("INSERT IGNORE INTO question_source_entries (id,source_id,company_id,question_id,"
                       +",".join(columns)+",fingerprint,created_at,updated_at) SELECT UUID(),s.id,c.id,NULL,"
                       +",".join(literal(origin[k]) for k in columns)
                       +",SHA2(CONCAT(s.id,'|',"+literal(origin["source_path"])+",'|',c.id,'|'),256),UTC_TIMESTAMP(6),UTC_TIMESTAMP(6) "
                       +"FROM question_sources s JOIN interview_companies c ON c.code="+literal(origin["company_code"])
                       +" WHERE s.source_url_hash="+literal(source["source_url_hash"])+";")
    sql.append("COMMIT;")
    path = Path(output)
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text("\n".join(sql)+"\n")
    return str(path)
