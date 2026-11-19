"""Public catalog snapshots and sync storage queries; no user/business tables are read."""

import hashlib
from urllib.parse import urlsplit

from sqlalchemy import delete, func, select

from app.core.security import new_id, utcnow
from app.db.models import Base
from app.schemas.question_sync import (
    CompanyData,
    EntryData,
    PositionData,
    QuestionData,
    SourceData,
    entity_key,
)

KINDS = {
    "SOURCE": ("question_sources", SourceData),
    "COMPANY": ("interview_companies", CompanyData),
    "POSITION": ("interview_positions", PositionData),
    "QUESTION": ("question_items", QuestionData),
    "ENTRY": ("question_source_entries", EntryData),
}


def table(name):
    return Base.metadata.tables[name]


def find(db, table_name, lock=False, **where):
    tab = table(table_name)
    query = select(tab).where(*(tab.c[key] == value for key, value in where.items()))
    return db.execute(query.with_for_update() if lock else query).mappings().first()


def insert(db, table_name, **values):
    row = {"id": new_id(), "created_at": utcnow(), "updated_at": utcnow(), **values}
    db.execute(table(table_name).insert().values(**row))
    return row


def update(db, table_name, row_id, **values):
    db.execute(
        table(table_name)
        .update()
        .where(table(table_name).c.id == row_id)
        .values(updated_at=utcnow(), **values)
    )


def source(db, source_hash):
    return find(db, "question_sources", source_url_hash=source_hash)


def dependencies(db, record):
    kind, data = record["kind"], record["data"]
    if kind == "QUESTION":
        return (
            source(db, data["source_url_hash"]) is not None
            and all(find(db, "interview_positions", code=c) for c in data["positions"])
            and all(find(db, "interview_companies", code=c["code"]) for c in data["companies"])
        )
    if kind == "ENTRY":
        return (
            source(db, data["source_url_hash"]) is not None
            and find(db, "interview_companies", code=data["company_code"]) is not None
            and (
                not data["question_hash"]
                or find(db, "question_items", normalized_hash=data["question_hash"]) is not None
            )
        )
    return True


def locate(db, record):
    kind, data = record["kind"], record["data"]
    name = KINDS[kind][0]
    if kind in ("COMPANY", "POSITION"):
        return find(db, name, lock=True, code=data["code"])
    if kind == "SOURCE":
        return find(db, name, lock=True, source_url_hash=data["source_url_hash"])
    if kind == "QUESTION":
        return find(db, name, lock=True, normalized_hash=data["normalized_hash"])
    if not dependencies(db, record):
        return None
    return find(db, name, lock=True, fingerprint=entry_values(db, data)["fingerprint"])


def entry_values(db, data):
    sid = source(db, data["source_url_hash"])["id"]
    cid = find(db, "interview_companies", code=data["company_code"])["id"]
    qid = (
        find(db, "question_items", normalized_hash=data["question_hash"])["id"]
        if data["question_hash"]
        else None
    )
    fingerprint = hashlib.sha256(f"{sid}|{data['source_path']}|{cid}|{qid or ''}".encode()).hexdigest()
    return {
        k: v for k, v in data.items() if k not in ("source_url_hash", "company_code", "question_hash")
    } | {"source_id": sid, "company_id": cid, "question_id": qid, "fingerprint": fingerprint}


def question_record(row, sources, position_links, company_links):
    values = {
        key: row[key]
        for key in QuestionData.model_fields
        if key not in {"source_url_hash", "positions", "companies"}
    }
    values.update(
        source_url_hash=sources[row["source_id"]]["source_url_hash"],
        positions=sorted(position_links.get(row["id"], [])),
        companies=sorted(company_links.get(row["id"], []), key=lambda c: c["code"]),
    )
    return {"kind": "QUESTION", "data": values}


def snapshots(db, eligible_only=True):
    sources = {r["id"]: dict(r) for r in db.execute(select(table("question_sources"))).mappings()}
    companies = {r["id"]: dict(r) for r in db.execute(select(table("interview_companies"))).mappings()}
    positions = {r["id"]: dict(r) for r in db.execute(select(table("interview_positions"))).mappings()}
    questions = {r["id"]: dict(r) for r in db.execute(select(table("question_items"))).mappings()}
    position_links, company_links = {}, {}
    for link in db.execute(select(table("question_position_links"))).mappings():
        position_links.setdefault(link["question_id"], []).append(positions[link["position_id"]]["code"])
    for link in db.execute(select(table("question_company_links"))).mappings():
        company_links.setdefault(link["question_id"], []).append(
            {
                "code": companies[link["company_id"]]["code"],
                "association_type": link["association_type"],
                "evidence_url": link["evidence_url"],
            }
        )
    records = []
    for kind, rows in (("COMPANY", companies), ("POSITION", positions), ("SOURCE", sources)):
        fields = KINDS[kind][1].model_fields
        records.extend({"kind": kind, "data": {key: row[key] for key in fields}} for row in rows.values())
    eligible = set()
    for row in questions.values():
        origin = sources[row["source_id"]]
        if eligible_only and (
            not row["commercial_allowed"]
            or not origin["commercial_allowed"]
            or origin["permission_status"] not in {"OPEN_LICENSE", "AUTHORIZED"}
        ):
            continue
        eligible.add(row["id"])
        records.append(question_record(row, sources, position_links, company_links))
    for entry in db.execute(select(table("question_source_entries"))).mappings():
        if entry["question_id"] and entry["question_id"] not in eligible:
            continue
        values = {
            key: entry[key]
            for key in EntryData.model_fields
            if key not in {"source_url_hash", "company_code", "question_hash"}
        }
        values.update(
            source_url_hash=sources[entry["source_id"]]["source_url_hash"],
            company_code=companies[entry["company_id"]]["code"],
            question_hash=questions[entry["question_id"]]["normalized_hash"]
            if entry["question_id"]
            else None,
        )
        records.append({"kind": "ENTRY", "data": values})
    order = {kind: i for i, kind in enumerate(("COMPANY", "POSITION", "SOURCE", "QUESTION", "ENTRY"))}
    return sorted(records, key=lambda r: (order[r["kind"]], entity_key(r)))


def current_record(db, record, row):
    kind = record["kind"]
    if kind in {"SOURCE", "COMPANY", "POSITION"}:
        return {"kind": kind, "data": {key: row[key] for key in KINDS[kind][1].model_fields}}
    if kind == "ENTRY":
        values = {
            key: row[key]
            for key in EntryData.model_fields
            if key not in {"source_url_hash", "company_code", "question_hash"}
        }
        values.update(
            source_url_hash=find(db, "question_sources", id=row["source_id"])["source_url_hash"],
            company_code=find(db, "interview_companies", id=row["company_id"])["code"],
            question_hash=find(db, "question_items", id=row["question_id"])["normalized_hash"]
            if row["question_id"]
            else None,
        )
        return {"kind": kind, "data": values}
    pos, comp = table("question_position_links"), table("question_company_links")
    positions, companies = table("interview_positions"), table("interview_companies")
    codes = list(
        db.scalars(
            select(positions.c.code)
            .join(pos, pos.c.position_id == positions.c.id)
            .where(pos.c.question_id == row["id"])
        )
    )
    links = [
        dict(r)
        for r in db.execute(
            select(comp.c.association_type, comp.c.evidence_url, companies.c.code)
            .join(companies, companies.c.id == comp.c.company_id)
            .where(comp.c.question_id == row["id"])
        ).mappings()
    ]
    return question_record(
        row,
        {row["source_id"]: find(db, "question_sources", id=row["source_id"])},
        {row["id"]: codes},
        {row["id"]: links},
    )


def apply_record(db, record, existing=None):
    kind, values = record["kind"], dict(record["data"])
    name = KINDS[kind][0]
    if kind == "SOURCE" and not existing:
        parts = urlsplit(values["source_url"]).path.strip("/").split("/")
        values.update(
            owner=parts[0] if values["source_type"] == "GITHUB" else None,
            repo=parts[1] if values["source_type"] == "GITHUB" else None,
            enabled=False,
            include_json={},
            cursor_json={},
        )
    elif kind == "ENTRY":
        values = entry_values(db, values)
    elif kind == "QUESTION":
        codes, links = values.pop("positions"), values.pop("companies")
        values["source_id"] = source(db, values.pop("source_url_hash"))["id"]
        mapped_positions = [find(db, "interview_positions", code=c) for c in codes]
        values.update(
            position_codes_json=sorted(codes),
            job_families_json=sorted({p["family"] for p in mapped_positions}),
            company_labels_json=sorted(
                {find(db, "interview_companies", code=c["code"])["name"] for c in links}
            ),
        )
    if existing:
        update(db, name, existing["id"], **values)
        row = dict(existing) | values
    else:
        row = insert(db, name, **values)
    if kind == "QUESTION":
        for link_table in ("question_position_links", "question_company_links"):
            db.execute(delete(table(link_table)).where(table(link_table).c.question_id == row["id"]))
        for code in codes:
            db.execute(
                table("question_position_links")
                .insert()
                .values(
                    id=new_id(),
                    question_id=row["id"],
                    position_id=find(db, "interview_positions", code=code)["id"],
                    created_at=utcnow(),
                )
            )
        for link in links:
            insert(
                db,
                "question_company_links",
                question_id=row["id"],
                company_id=find(db, "interview_companies", code=link["code"])["id"],
                association_type=link["association_type"],
                evidence_url=link["evidence_url"],
            )
    return row


def locked_target(db, target_id):
    tab = table("question_sync_targets")
    return (
        db.execute(select(tab).where(tab.c.id == target_id).with_for_update(skip_locked=True))
        .mappings()
        .first()
    )


def pending_batch(db, target_id):
    tab = table("question_sync_batches")
    return (
        db.execute(
            select(tab)
            .where(tab.c.target_id == target_id, tab.c.status == "PENDING")
            .order_by(tab.c.created_at, tab.c.id)
            .limit(1)
        )
        .mappings()
        .first()
    )


def states(db, target_id):
    tab = table("question_sync_states")
    return {
        r["entity_key"]: dict(r)
        for r in db.execute(select(tab).where(tab.c.target_id == target_id)).mappings()
    }


def receiver_summary(db, client_id):
    receipts, managed = table("question_sync_receipts"), table("question_sync_entities")
    return {
        "protocol_version": 1,
        "received_batches": db.scalar(
            select(func.count()).select_from(receipts).where(receipts.c.client_id == client_id)
        ),
        "managed_questions": db.scalar(
            select(func.count())
            .select_from(managed)
            .where(managed.c.client_id == client_id, managed.c.entity_key.like("QUESTION:%"))
        ),
        "last_received_at": db.scalar(
            select(func.max(receipts.c.created_at)).where(receipts.c.client_id == client_id)
        ),
    }
