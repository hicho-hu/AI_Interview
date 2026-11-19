from sqlalchemy import func, select

from app.db.models import Base

JOB_ID = "big-tech-cn"
COMPANY_CODES = ["ALIBABA", "TENCENT", "BYTEDANCE", "BAIDU", "JD", "HUAWEI", "MEITUAN"]


def table():
    return Base.metadata.tables["question_collection_jobs"]


def job(db, lock=False):
    query = select(table()).where(table().c.id == JOB_ID)
    return db.execute(query.with_for_update() if lock else query).mappings().first()


def valid_count(db, codes):
    questions, sources, links, companies = (Base.metadata.tables[name] for name in
        ("question_items", "question_sources", "question_company_links", "interview_companies"))
    position_links = Base.metadata.tables["question_position_links"]
    positions = Base.metadata.tables["interview_positions"]
    positioned = select(position_links.c.question_id).join(positions, positions.c.id == position_links.c.position_id).where(positions.c.status == "ACTIVE")
    return db.scalar(select(func.count(func.distinct(questions.c.id))).select_from(
        questions.join(sources, sources.c.id == questions.c.source_id)
        .join(links, links.c.question_id == questions.c.id).join(companies, companies.c.id == links.c.company_id))
        .where(questions.c.status == "ACTIVE", questions.c.language == "zh-CN", questions.c.commercial_allowed.is_(True),
               questions.c.review_status != "REJECTED", sources.c.permission_status.in_(["OPEN_LICENSE", "AUTHORIZED"]),
               sources.c.commercial_allowed.is_(True), links.c.association_type != "UNVERIFIED",
               companies.c.code.in_(codes), companies.c.status == "ACTIVE", questions.c.id.in_(positioned))) or 0


def next_sources(db, limit, metadata=False):
    sources = Base.metadata.tables["question_sources"]
    eligibility = ((sources.c.permission_status == "METADATA_ONLY")
                   & sources.c.source_type.in_(["WEB", "RSS"])) if metadata else (
        sources.c.permission_status.in_(["OPEN_LICENSE", "AUTHORIZED"])
        & sources.c.commercial_allowed.is_(True)
        & sources.c.source_type.in_(["GITHUB", "RSS"]))
    return [dict(row) for row in db.execute(select(sources).where(
        sources.c.enabled.is_(True), eligibility)
        .order_by(sources.c.last_crawl_at.is_not(None), sources.c.last_crawl_at, sources.c.created_at).limit(limit)).mappings()]


def refresh_count(db):
    row = job(db, lock=True)
    if not row:
        return None
    from app.core.security import utcnow

    count = valid_count(db, row["company_codes_json"])
    db.execute(table().update().where(table().c.id == row["id"]).values(last_count=count,updated_at=utcnow()))
    return count
