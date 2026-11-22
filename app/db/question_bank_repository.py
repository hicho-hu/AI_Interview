"""Queries for company profiles and traceable many-to-many question associations."""

import hashlib

from sqlalchemy import delete, func, or_, select
from sqlalchemy.exc import IntegrityError

from app.core.security import new_id, utcnow
from app.db.models import Base


def tables():
    return tuple(
        Base.metadata.tables[name]
        for name in (
            "interview_companies",
            "question_company_links",
            "question_source_entries",
            "question_items",
        )
    )


def pending_without_positions(db):
    items = Base.metadata.tables["question_items"]
    links = Base.metadata.tables["question_position_links"]
    return [dict(row) for row in db.execute(select(items).where(
        items.c.status == "ACTIVE", items.c.review_status == "PENDING",
        items.c.id.not_in(select(links.c.question_id)),
    ).with_for_update()).mappings()]


def source_by_id(db, source_id):
    table = Base.metadata.tables["question_sources"]
    row = db.execute(select(table).where(table.c.id == source_id)).mappings().one()
    return dict(row)


def question_by_id(db, question_id):
    table = Base.metadata.tables["question_items"]
    return dict(db.execute(select(table).where(table.c.id == question_id)).mappings().one())


def pending_publication(db):
    questions, sources = tables()[3], Base.metadata.tables["question_sources"]
    permitted = select(sources.c.id).where(sources.c.permission_status.in_(["OPEN_LICENSE","AUTHORIZED"]),
                                         sources.c.commercial_allowed.is_(True))
    return [dict(row) for row in db.execute(select(questions).where(
        questions.c.status.in_(["ACTIVE","RESTRICTED"]),questions.c.review_status == "PENDING",
        questions.c.commercial_allowed.is_(True),questions.c.source_id.in_(permitted))
        .order_by(questions.c.id).with_for_update()).mappings()]


def approve_pending_question(db, question_id):
    questions, sources = tables()[3], Base.metadata.tables["question_sources"]
    permitted = select(sources.c.id).where(sources.c.permission_status.in_(["OPEN_LICENSE","AUTHORIZED"]),
                                         sources.c.commercial_allowed.is_(True))
    return db.execute(questions.update().where(questions.c.id == question_id,questions.c.status == "ACTIVE",
        questions.c.review_status == "PENDING",questions.c.commercial_allowed.is_(True),
        questions.c.source_id.in_(permitted)).values(review_status="APPROVED",updated_at=utcnow())).rowcount


def reject_invalid_pending(db, question_id, expected_review="PENDING", expected_status="ACTIVE"):
    questions = tables()[3]
    return db.execute(questions.update().where(questions.c.id == question_id,questions.c.status == expected_status,
        questions.c.review_status == expected_review).values(status="RESTRICTED",review_status="REJECTED",updated_at=utcnow())).rowcount


def catalog_links(db, question_id, kind):
    table = Base.metadata.tables[kind]
    return [dict(row) for row in db.execute(select(table).where(table.c.question_id == question_id)).mappings()]


def restrict_question(db, question_id):
    items = Base.metadata.tables["question_items"]
    db.execute(items.update().where(items.c.id == question_id, items.c.review_status == "PENDING").values(
        status="RESTRICTED", updated_at=utcnow()))


def unverify_question_company(db, question_id):
    table = Base.metadata.tables["question_company_links"]
    db.execute(table.update().where(table.c.question_id == question_id).values(
        association_type="UNVERIFIED", updated_at=utcnow()))


def companies(db, public=False, position_code=""):
    company, links, entries, items = tables()
    sources = Base.metadata.tables["question_sources"]
    query = select(company).order_by(company.c.sort_order, company.c.name)
    if public:
        query = query.where(company.c.status == "ACTIVE")
    rows = [dict(row) for row in db.execute(query).mappings()]
    counts = {
        row.company_id: row.count
        for row in db.execute(
            select(links.c.company_id, func.count().label("count"))
            .join(items, items.c.id == links.c.question_id)
            .join(sources, sources.c.id == items.c.source_id)
            .where(
                items.c.status == "ACTIVE",
                items.c.review_status == "APPROVED",
                items.c.commercial_allowed.is_(True),
                links.c.association_type != "UNVERIFIED",
                sources.c.permission_status.in_(["AUTHORIZED", "OPEN_LICENSE"]),
                sources.c.commercial_allowed.is_(True),
                *([items.c.id.in_(position_filter([position_code, "GENERAL"]))] if position_code else []),
            )
            .group_by(links.c.company_id)
        )
    }
    indexed = (
        {}
        if public
        else {
            row.company_id: row.count
            for row in db.execute(
                select(entries.c.company_id, func.count().label("count")).group_by(entries.c.company_id)
            )
        }
    )
    linked = (
        {}
        if public
        else {
            row.company_id: row.count
            for row in db.execute(
                select(links.c.company_id, func.count().label("count")).group_by(links.c.company_id)
            )
        }
    )
    for row in rows:
        row["question_count"] = counts.get(row["id"], 0)
        if not public:
            row["source_entry_count"] = indexed.get(row["id"], 0)
            row["linked_question_count"] = linked.get(row["id"], 0)
    return rows


def get_company(db, identifier):
    company = tables()[0]
    return (
        db.execute(select(company).where(or_(company.c.id == identifier, company.c.code == identifier)))
        .mappings()
        .first()
    )


def resolve_companies(db, labels):
    names = {str(value).casefold() for value in labels}
    return [
        dict(row)
        for row in db.execute(select(tables()[0])).mappings()
        if names
        & {
            row["id"].casefold(),
            row["code"].casefold(),
            row["name"].casefold(),
            *(str(alias).casefold() for alias in row["aliases_json"]),
        }
    ]


def save_company(db, values, identifier=None):
    table = tables()[0]
    now = utcnow()
    if identifier:
        db.execute(table.update().where(table.c.id == identifier).values(**values, updated_at=now))
        return dict(get_company(db, identifier))
    row = {**values, "id": new_id(), "created_at": now, "updated_at": now}
    db.execute(table.insert().values(**row))
    return row


def bind_question(
    db, question_id, company_rows, evidence_url, association_type="PUBLIC_REPORT", replace=False
):
    _, links, _, items = tables()
    # Serialize concurrent source ingestion and administrative changes for the same question.
    db.execute(select(items.c.id).where(items.c.id == question_id).with_for_update()).first()
    if replace:
        db.execute(delete(links).where(links.c.question_id == question_id))
    for company in company_rows:
        existing = db.execute(
            select(links.c.id).where(links.c.question_id == question_id, links.c.company_id == company["id"])
        ).first()
        if not existing:
            db.execute(
                links.insert().values(
                    id=new_id(),
                    question_id=question_id,
                    company_id=company["id"],
                    association_type=association_type,
                    evidence_url=evidence_url,
                    created_at=utcnow(),
                    updated_at=utcnow(),
                )
            )
    names = db.scalars(
        select(tables()[0].c.name)
        .join(links, links.c.company_id == tables()[0].c.id)
        .where(links.c.question_id == question_id)
    ).all()
    db.execute(
        items.update()
        .where(items.c.id == question_id)
        .values(company_labels_json=sorted(names), updated_at=utcnow())
    )


def store_source_entry(db, source, record, company, question_id=None):
    entries = tables()[2]
    digest = hashlib.sha256(
        f"{source['id']}|{record['path']}|{company['id']}|{question_id or ''}".encode()
    ).hexdigest()
    existing = db.execute(select(entries.c.id).where(entries.c.fingerprint == digest)).first()
    values = dict(
        question_id=question_id,
        title=(record.get("title") or record["path"])[:500],
        source_url=record["url"],
        source_path=record["path"],
        source_revision=record.get("revision"),
        content_scope="QUESTION_TEXT" if question_id else "METADATA_ONLY",
        license_type=source["license_type"],
        attribution=source["author_name"],
        updated_at=utcnow(),
    )
    if existing:
        db.execute(entries.update().where(entries.c.id == existing.id).values(**values))
        return False
    try:
        with db.begin_nested():
            db.execute(
                entries.insert().values(
                    id=new_id(),
                    source_id=source["id"],
                    company_id=company["id"],
                    fingerprint=digest,
                    created_at=utcnow(),
                    **values,
                )
            )
    except IntegrityError:
        existing = db.execute(select(entries.c.id).where(entries.c.fingerprint == digest)).first()
        if not existing:
            raise
        db.execute(entries.update().where(entries.c.id == existing.id).values(**values))
        return False
    return True


def source_entries(db, company_id="", page=1, page_size=30):
    company, _, entries, _ = tables()
    query = select(entries, company.c.name.label("company_name")).join(
        company, entries.c.company_id == company.c.id
    )
    if company_id:
        query = query.where(entries.c.company_id == company_id)
    total = db.scalar(select(func.count()).select_from(query.subquery()))
    rows = db.execute(
        query.order_by(entries.c.created_at.desc()).offset((page - 1) * page_size).limit(page_size)
    ).mappings()
    return {"items": [dict(row) for row in rows], "total": total, "page": page, "page_size": page_size}


def question_associations(db, question_ids):
    company, links, _, _ = tables()
    result = {}
    for row in db.execute(
        select(links, company.c.name.label("company_name"))
        .join(company, company.c.id == links.c.company_id)
        .where(links.c.question_id.in_(question_ids))
    ).mappings():
        result.setdefault(row["question_id"], []).append(dict(row))
    return result


def positions(db, public=False):
    table = Base.metadata.tables["interview_positions"]
    query = select(table).order_by(table.c.sort_order)
    if public:
        query = query.where(table.c.status == "ACTIVE")
    return [dict(row) for row in db.execute(query).mappings()]


def bind_positions(db, question_id, codes, replace=False):
    table = Base.metadata.tables["interview_positions"]
    links = Base.metadata.tables["question_position_links"]
    items = tables()[3]
    db.execute(select(items.c.id).where(items.c.id == question_id).with_for_update()).first()
    if replace:
        db.execute(delete(links).where(links.c.question_id == question_id))
    rows = (
        db.execute(select(table).where(table.c.code.in_(codes), table.c.status == "ACTIVE")).mappings().all()
    )
    for row in rows:
        if not db.execute(
            select(links.c.id).where(links.c.question_id == question_id, links.c.position_id == row["id"])
        ).first():
            db.execute(
                links.insert().values(
                    id=new_id(), question_id=question_id, position_id=row["id"], created_at=utcnow()
                )
            )
    current = db.execute(
        select(table.c.code, table.c.family)
        .join(links, links.c.position_id == table.c.id)
        .where(links.c.question_id == question_id)
    ).all()
    db.execute(
        items.update()
        .where(items.c.id == question_id)
        .values(
            position_codes_json=sorted({row.code for row in current}),
            job_families_json=sorted({row.family for row in current}),
            updated_at=utcnow(),
        )
    )


def position_filter(codes):
    links = Base.metadata.tables["question_position_links"]
    table = Base.metadata.tables["interview_positions"]
    return (
        select(links.c.question_id)
        .join(table, links.c.position_id == table.c.id)
        .where(table.c.code.in_(codes), table.c.status == "ACTIVE")
    )


def public_company_questions(db, company_id, position_code="", page=1, page_size=20):
    _, links, _, items = tables()
    sources = Base.metadata.tables["question_sources"]
    query = (
        select(items, links.c.association_type)
        .join(links, links.c.question_id == items.c.id)
        .join(sources, sources.c.id == items.c.source_id)
        .where(
            links.c.company_id == company_id,
            links.c.association_type != "UNVERIFIED",
            items.c.status == "ACTIVE",
            items.c.review_status == "APPROVED",
            items.c.commercial_allowed.is_(True),
            sources.c.permission_status.in_(["AUTHORIZED", "OPEN_LICENSE"]),
            sources.c.commercial_allowed.is_(True),
        )
    )
    if position_code:
        query = query.where(items.c.id.in_(position_filter([position_code, "GENERAL"])))
    total = db.scalar(select(func.count()).select_from(query.subquery()))
    fields = (
        "id",
        "question_text",
        "question_type",
        "skills_json",
        "difficulty",
        "company_labels_json",
        "position_codes_json",
        "source_url",
        "attribution",
        "license_type",
        "association_type",
    )
    rows = db.execute(
        query.order_by(items.c.created_at, items.c.id).offset((page - 1) * page_size).limit(page_size)
    ).mappings()
    return {
        "items": [{key: row[key] for key in fields} for row in rows],
        "total": total,
        "page": page,
        "page_size": page_size,
    }
