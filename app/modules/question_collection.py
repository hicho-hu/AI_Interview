"""Durable, bounded collection cycles; the database is the progress authority."""

import hashlib
import re
from datetime import timedelta
from urllib.parse import urlencode

from sqlalchemy import select

from app.core.security import new_id, utcnow
from app.db import question_collection_repository as repo
from app.db.models import Base
from app.modules.media.service import aware
from app.modules.question_bank import ALLOWED_LICENSES, QuestionBankService
from app.modules.question_language import is_chinese_question
from app.schemas.admin import QuestionSourceCreate

DISCOVERY_QUERIES = [
    "测试 面试 license:mit fork:false archived:false", "SDET interview license:mit fork:false archived:false",
    "面经 license:mit fork:false archived:false", "面试题 license:mit fork:false archived:false",
    "面经 license:apache-2.0 fork:false archived:false",
    *[f"{name} 面试 license:mit fork:false archived:false" for name in ("阿里", "腾讯", "字节", "百度", "京东", "华为", "美团")],
]


class QuestionCollectionService:
    def __init__(self, runtime):
        self.rt = runtime

    def configure(self, target=5001, interval=300, batch=3, discover=True):
        with self.rt.db.session() as db:
            old = repo.job(db, lock=True)
            values = dict(enabled=True, interval_seconds=interval, target_count=target,
                          company_codes_json=repo.COMPANY_CODES, status="WAITING", batch_sources=batch,
                          discovery_enabled=discover, next_run_at=utcnow(), updated_at=utcnow())
            if old:
                # Keep an active execution lease; configuration changes never spawn overlapping runs.
                if old["status"] == "RUNNING" and old["lease_until"] and aware(old["lease_until"]) > utcnow():
                    values["status"] = "RUNNING"
                db.execute(repo.table().update().where(repo.table().c.id == repo.JOB_ID).values(**values))
            else:
                db.execute(repo.table().insert().values(id=repo.JOB_ID, **values))
            sources = Base.metadata.tables["question_sources"]
            for source in db.execute(select(sources).where(sources.c.enabled.is_(True),
                    sources.c.permission_status == "OPEN_LICENSE", sources.c.source_type == "GITHUB")).mappings():
                options = {"require_company": True, **source["include_json"], "transport": "git"}
                db.execute(sources.update().where(sources.c.id == source["id"]).values(include_json=options, updated_at=utcnow()))
        return self.status()

    def status(self):
        with self.rt.db.session() as db:
            row = repo.job(db)
            return {**dict(row), "auto_publish":self.rt.settings.question_collection_auto_publish,
                    "current_count": repo.valid_count(db, row["company_codes_json"])} if row else {"enabled":False,"status":"DISABLED"}

    def restrict_english(self):
        table = Base.metadata.tables["question_items"]
        with self.rt.db.session() as db:
            snapshot = [dict(row) for row in db.execute(select(table.c.id, table.c.question_text,
                table.c.language, table.c.status, table.c.review_status).where(table.c.status == "ACTIVE")).mappings()
                if row["language"].lower().startswith("en") or not is_chinese_question(row["question_text"])]
            for row in snapshot:
                db.execute(table.update().where(table.c.id == row["id"], table.c.status == "ACTIVE").values(
                    status="RESTRICTED", updated_at=utcnow()))
            job = repo.job(db, lock=True)
            if job:
                summary = {**job["summary_json"], "offlined_existing_english":job["summary_json"].get("offlined_existing_english",0)+len(snapshot)}
                count = repo.valid_count(db, job["company_codes_json"])
                db.execute(repo.table().update().where(repo.table().c.id == repo.JOB_ID).values(
                    summary_json=summary, last_count=count, updated_at=utcnow()))
        return snapshot

    def discover(self, db, cursor):
        service = QuestionBankService(db, self.rt.settings.github_token)
        query = DISCOVERY_QUERIES[cursor % len(DISCOVERY_QUERIES)]
        page = 1 + (cursor // len(DISCOVERY_QUERIES)) % 10
        headers = {"Accept":"application/vnd.github+json"}
        if self.rt.settings.github_token:
            headers["Authorization"] = f"Bearer {self.rt.settings.github_token}"
        result = service._request("https://api.github.com/search/repositories?" + urlencode(
            {"q":query, "sort":"stars", "order":"desc", "per_page":30, "page":page}), headers).json()
        sources, companies = service.sources, Base.metadata.tables["interview_companies"]
        rules = []
        for company in db.execute(select(companies).where(companies.c.code.in_(repo.COMPANY_CODES))).mappings():
            aliases = [company["name"], *company["aliases_json"]]
            pattern = "|".join(re.escape(name) if not name.isascii() else rf"(?i:(?<![a-z0-9]){re.escape(name)}(?![a-z0-9]))" for name in aliases)
            rules.append({"pattern":pattern, "companies":[company["name"]]})
        registered = []
        for repository in result.get("items", []):
            if len(str(repository.get("description") or "")) > 1000:
                continue
            if not re.search(r"interview|面经|面试|八股|校招|秋招|春招", str(repository.get("full_name", "")) + " " + str(repository.get("description") or ""), re.I):
                continue
            license_id = (repository.get("license") or {}).get("spdx_id")
            if license_id not in ALLOWED_LICENSES or repository.get("fork") or repository.get("archived"):
                continue
            url = repository.get("html_url", "")
            if not re.fullmatch(r"https://github\.com/[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+", url):
                continue
            digest = hashlib.sha256(url.casefold().encode()).hexdigest()
            if db.scalar(select(sources.c.id).where(sources.c.source_url_hash == digest)):
                continue
            values = QuestionSourceCreate(name=("中文面经自动发现·" + repository["full_name"])[:200],
                author_name=repository["owner"]["login"], source_type="GITHUB", source_url=url,
                branch=repository.get("default_branch") or "main", permission_status="OPEN_LICENSE",
                license_type=license_id, commercial_allowed=True, attribution_required=True, enabled=True,
                include_json={"include":["*.md"], "exclude":["node_modules/", "vendor/", "translations/"],
                    "transport":"git", "require_company":True, "strict_question_hints":True,
                    "company_path_rules":rules, "question_min_length":8, "max_files_per_run":30,
                    "question_patterns":[r"^\s*#{1,6}\s+(?:(?:Q\s*)?\d+[:：.)、]\s*)?(.+)$",
                        r"^\s*(?:\d+[.)、]|[-*+])\s+(.+)$"]}).model_dump()
            registered.append(service.add_source(values)["id"])
            if len(registered) >= 2:
                break
        return registered

    def run_cycle(self, force=False):
        if not self.rt.settings.question_collection_enabled:
            return {"status":"HOST_DISABLED"}
        now, token = utcnow(), new_id()
        with self.rt.db.session() as db:
            row = repo.job(db, lock=True)
            if not row or not row["enabled"]:
                return {"status":"DISABLED"}
            count = repo.valid_count(db, row["company_codes_json"])
            if count >= row["target_count"]:
                db.execute(repo.table().update().where(repo.table().c.id == repo.JOB_ID).values(
                    enabled=False,status="TARGET_REACHED",last_count=count,next_run_at=None,
                    lease_token=None,lease_until=None,updated_at=now))
                return {"status":"TARGET_REACHED","current_count":count}
            if row["lease_until"] and aware(row["lease_until"]) > now:
                return {"status":"ALREADY_RUNNING"}
            if not force and row["next_run_at"] and aware(row["next_run_at"]) > now + timedelta(seconds=5):
                return {"status":"NOT_DUE"}
            job = dict(row)
            db.execute(repo.table().update().where(repo.table().c.id == repo.JOB_ID).values(
                status="RUNNING",lease_token=token,lease_until=now+timedelta(minutes=30),
                last_started_at=now,next_run_at=now+timedelta(seconds=row["interval_seconds"]),
                discovery_cursor=row["discovery_cursor"]+1,updated_at=now))
        summary = {"offlined_existing_english":job["summary_json"].get("offlined_existing_english",0),
                   "before_count":count,"created_count":0,"indexed_count":0,
                   "automatic_published_count":0,"filtered_invalid_count":0,
                   "filtered_english_count":0,"discovered_sources":[],"runs":[]}
        errors = []
        try:
            if job["discovery_enabled"]:
                try:
                    with self.rt.db.session() as db:
                        summary["discovered_sources"] = self.discover(db, job["discovery_cursor"])
                except Exception as exc:
                    errors.append("来源发现暂不可用：" + str(exc)[:220])
            with self.rt.db.session() as db:
                # Independent budget keeps public indexes updating even with a large GitHub backlog.
                sources = [*repo.next_sources(db, 3, metadata=True),
                           *repo.next_sources(db, job["batch_sources"])]
            for source in sources:
                with self.rt.db.session() as db:
                    if repo.valid_count(db, job["company_codes_json"]) >= job["target_count"]:
                        break
                    result = QuestionBankService(db, self.rt.settings.github_token,
                        auto_publish=self.rt.settings.question_collection_auto_publish).crawl_source(source,"SCHEDULED")
                    summary["runs"].append(result)
                    summary["created_count"] += result["created_count"]
                    summary["indexed_count"] += result.get("indexed_count", 0)
                    summary["automatic_published_count"] += result.get("automatic_published_count",0)
                    summary["filtered_invalid_count"] += result.get("filtered_invalid_count",0)
                    summary["filtered_english_count"] += result["filtered_english_count"]
                    if result["status"] in ("FAILED", "PARTIAL"):
                        errors.extend(result["errors"][:1])
                with self.rt.db.session() as db:
                    db.execute(repo.table().update().where(repo.table().c.id == repo.JOB_ID,
                        repo.table().c.lease_token == token).values(lease_until=utcnow()+timedelta(minutes=30),updated_at=utcnow()))
        except Exception as exc:
            errors.append(str(exc)[:300])
        with self.rt.db.session() as db:
            current = repo.job(db, lock=True)
            if current["lease_token"] != token:
                return {"status":"LEASE_LOST"}
            count = repo.valid_count(db, current["company_codes_json"])
            reached = count >= current["target_count"]
            summary.update(current_count=count,target_count=current["target_count"])
            db.execute(repo.table().update().where(repo.table().c.id == repo.JOB_ID,
                repo.table().c.lease_token == token).values(last_count=count,summary_json=summary,
                    status="TARGET_REACHED" if reached else "WAITING" if current["enabled"] else "DISABLED",enabled=current["enabled"] and not reached,
                    lease_token=None,lease_until=None,last_finished_at=utcnow(),
                    next_run_at=None if reached else now+timedelta(seconds=job["interval_seconds"]),
                    last_error="; ".join(errors)[:1000] or None,updated_at=utcnow()))
        return {"status":"TARGET_REACHED" if reached else "WAITING",**summary,"errors":errors}
