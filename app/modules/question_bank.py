"""Licensed question ingestion, governance and deterministic interview matching."""

import hashlib
import re
import time
import uuid
import xml.etree.ElementTree as ET
from urllib.parse import quote, urlparse

import httpx
from sqlalchemy import and_, or_, select
from sqlalchemy.exc import IntegrityError

from app.core.errors import require
from app.core.security import utcnow
from app.db import question_bank_repository as catalog
from app.modules.question_language import is_chinese_question
from app.modules.question_positions import question_positions, recruitment_positions, source_position_context
from app.modules.question_quality import company_context, is_interview_prompt, is_publishable_prompt

ALLOWED_LICENSES = {"MIT", "Apache-2.0", "BSD-2-Clause", "BSD-3-Clause", "ISC", "CC0-1.0"}
QUESTION_HINTS = (
    "?",
    "？",
    "如何",
    "为什么",
    "什么是",
    "请介绍",
    "谈谈",
    "怎样",
    "describe",
    "how ",
    "what ",
    "why ",
    "explain ",
    "tell me ",
    "talk about ",
    "give an example",
)


def classify_question(value):
    text = value.casefold()
    for hints, label in (
        (("设计", "架构", "design", "百万级"), "架构设计"),
        (("故障", "排查", "定位", "积压", "线上", "troubleshoot"), "故障处理"),
        (("项目", "负责", "经历", "项目中", "project"), "项目经验"),
        (("综合", "全链路", "整体方案"), "综合能力"),
        (("什么是", "原理", "区别", "基础", "what is"), "基础能力"),
    ):
        if any(hint in text for hint in hints):
            return label
    return "技术深度"


def clean_text(value):
    value = re.sub(r"```.*?```", " ", value or "", flags=re.S)
    value = re.sub(r"!\[[^]]*\]\([^)]*\)", " ", value)
    value = re.sub(r"\[([^]]+)\]\([^)]*\)", r"\1", value)
    value = re.sub(r"^\s{0,3}#{1,6}\s*", "", value, flags=re.M)
    value = re.sub(r"^\s*(?:[-*+]\s+|\d+[.)、]\s+)", "", value, flags=re.M)
    return re.sub(r"\s+", " ", value).strip()


def hash_text(value):
    normalized = re.sub(r"\W+", "", value.casefold(), flags=re.UNICODE)
    return hashlib.sha256(normalized.encode()).hexdigest()


def question_candidates(text, options=None):
    options = options or {}
    text = re.sub(r"\A\s*---[^\S\n]*\n.*?\n---[^\S\n]*(?:\n|$)", "", text or "", flags=re.S)
    lines = []
    fence = None
    for line in text.splitlines():
        marker = re.match(r"^\s*(`{3,}|~{3,})", line)
        if fence:
            if marker and marker[1][0] == fence[0] and len(marker[1]) >= len(fence):
                fence = None
            continue
        if marker:
            fence = marker[1]
            continue
        lines.append(line)
    # Numbered Q headings identify question bodies in mixed question/answer documents.
    headings = [
        match[1]
        for line in lines
        if (match := re.match(r"^\s*#{1,6}\s+Q\s*\d+\s*[:：.·-]\s*(.+)$", line, flags=re.I))
    ]
    patterns = options.get("question_patterns", [])
    if patterns:
        selected = [
            match[1]
            for line in lines
            for pattern in patterns
            if (match := re.match(pattern, line))
        ]
    else:
        selected = headings or lines
    minimum = max(6, int(options.get("question_min_length", 12)))
    found = []
    for line in selected:
        candidate = clean_text(line)
        if minimum <= len(candidate) <= 1200 and (
            patterns or headings or any(hint in candidate.casefold() for hint in QUESTION_HINTS)
        ):
            if options.get("strict_question_hints") and not is_interview_prompt(candidate):
                continue
            found.append(candidate)
    return list(dict.fromkeys(found))


class QuestionBankService:
    def __init__(self, db, github_token="", chinese_only=True, auto_publish=False):
        self.db, self.token, self.chinese_only = db, github_token, chinese_only
        self.auto_publish = auto_publish
        # App metadata is intentionally obtained from the mapped application models.
        from app.db.models import Base

        self.sources = Base.metadata.tables["question_sources"]
        self.items = Base.metadata.tables["question_items"]
        self.runs = Base.metadata.tables["question_crawl_runs"]

    def list_sources(self):
        return [
            dict(row)
            for row in self.db.execute(
                select(self.sources).order_by(self.sources.c.created_at.desc())
            ).mappings()
        ]

    def list_items(self, page=1, page_size=30, status="ACTIVE", company_id="", position_code=""):
        query = (
            select(self.items).where(self.items.c.status == status).order_by(self.items.c.created_at.desc())
        )
        if company_id:
            links = catalog.tables()[1]
            query = query.where(
                self.items.c.id.in_(select(links.c.question_id).where(links.c.company_id == company_id))
            )
        if position_code:
            query = query.where(self.items.c.id.in_(catalog.position_filter([position_code])))
        rows = [
            dict(row)
            for row in self.db.execute(query.offset((page - 1) * page_size).limit(page_size)).mappings()
        ]
        associations = catalog.question_associations(self.db, [row["id"] for row in rows]) if rows else {}
        for row in rows:
            row["company_associations"] = associations.get(row["id"], [])
        return rows

    def add_source(self, data):
        url = data["source_url"].strip()
        parsed = urlparse(url)
        require(
            parsed.scheme == "https" and parsed.hostname,
            "QUESTION_SOURCE_INVALID",
            "来源必须为 HTTPS URL",
            422,
        )
        if data["source_type"] == "GITHUB":
            match = re.fullmatch(r"https://github\.com/([^/]+)/([^/]+?)(?:\.git)?(?:/)?", url)
            require(match is not None, "QUESTION_SOURCE_INVALID", "GitHub 来源必须是仓库根地址", 422)
            data["owner"], data["repo"] = match.group(1), match.group(2)
        else:
            require(parsed.scheme == "https", "QUESTION_SOURCE_INVALID", "RSS 必须使用 HTTPS", 422)
            data.setdefault("owner", None)
            data.setdefault("repo", None)
        data.update(
            id=str(uuid.uuid4()),
            source_url_hash=hashlib.sha256(url.casefold().encode()).hexdigest(),
            cursor_json={},
            last_crawl_at=None,
            last_crawl_status=None,
            last_error=None,
            created_at=utcnow(),
            updated_at=utcnow(),
        )
        self.db.execute(self.sources.insert().values(**data))
        return {k: v for k, v in data.items() if k != "cursor_json"} | {"cursor_json": {}}

    def update_source(self, source_id, updates):
        row = (
            self.db.execute(select(self.sources).where(self.sources.c.id == source_id).with_for_update())
            .mappings()
            .first()
        )
        require(row is not None, "QUESTION_SOURCE_NOT_FOUND", "题库来源不存在", 404)
        safe = {
            k: v
            for k, v in updates.items()
            if k
            in {
                "name",
                "author_name",
                "include_json",
                "permission_status",
                "license_type",
                "commercial_allowed",
                "attribution_required",
                "enabled",
                "branch",
            }
        }
        safe["updated_at"] = utcnow()
        self.db.execute(self.sources.update().where(self.sources.c.id == source_id).values(**safe))
        return dict(row) | safe

    def crawl_enabled(self, trigger="SCHEDULED", source_ids=None):
        query = select(self.sources)
        if not source_ids:
            query = query.where(self.sources.c.enabled.is_(True))
        if source_ids:
            query = query.where(self.sources.c.id.in_(source_ids))
        sources = self.db.execute(query).mappings().all()
        return [self.crawl_source(dict(source), trigger) for source in sources]

    def _request(self, url, headers=None):
        with httpx.Client(
            timeout=httpx.Timeout(25),
            follow_redirects=False,
            headers={"User-Agent": "AI-Interview-QuestionBank/1.0", **(headers or {})},
        ) as client:
            for attempt in range(3):
                try:
                    response = client.get(url)
                    response.raise_for_status()
                    return response
                except httpx.TransportError:
                    if attempt == 2:
                        raise
                    time.sleep(0.5 * (attempt + 1))

    def crawl_source(self, source, trigger):
        filtered_english = 0
        indexed_count = 0
        published_count = 0
        filtered_invalid_count = 0
        started, counts, errors = (
            utcnow(),
            {"scanned_count": 0, "created_count": 0, "duplicate_count": 0, "failed_count": 0},
            [],
        )
        # Acquire the source before inserting the FK-linked run. Concurrent manual/Beat
        # crawls otherwise take shared FK locks and deadlock when both update the cursor.
        claimed = self.db.execute(select(self.sources.c.id).where(self.sources.c.id == source["id"])
                                  .with_for_update(skip_locked=True)).first()
        if not claimed:
            return {"run_id": None, "source_id": source["id"], "status": "ALREADY_RUNNING", **counts,
                    "indexed_count": 0, "filtered_english_count": 0, "errors": []}
        run_id = str(uuid.uuid4())
        self.db.execute(
            self.runs.insert().values(
                id=run_id,
                source_id=source["id"],
                trigger_type=trigger,
                status="RUNNING",
                **counts,
                error_summary=None,
                started_at=started,
                finished_at=None,
            )
        )
        try:
            metadata_only = source["permission_status"] == "METADATA_ONLY"
            permission = source["permission_status"] in ("AUTHORIZED", "OPEN_LICENSE")
            require(
                metadata_only or (permission and source["commercial_allowed"]),
                "QUESTION_LICENSE_BLOCKED",
                "来源许可或商业使用权限未确认，禁止采集题目正文",
                409,
            )
            if source["source_type"] == "GITHUB":
                if metadata_only:
                    records, cursor = self._metadata_records(source)
                else:
                    snapshot = None
                    if (source["include_json"] or {}).get("transport") == "git":
                        from app.core.config import Settings
                        from app.providers.github_questions import GitQuestionRepository

                        snapshot = GitQuestionRepository(source, Settings().question_source_cache_path, self.token)
                        license_info = snapshot.license()
                    else:
                        license_info = self._github_license(source)
                    require(
                        license_info in ALLOWED_LICENSES and source["license_type"] == license_info,
                        "QUESTION_LICENSE_BLOCKED",
                        "仓库实际许可证与已登记许可不一致或不在允许清单",
                        409,
                    )
                    records, cursor = snapshot.records() if snapshot else self._github_records(source)
            elif source["source_type"] == "WEB":
                require(
                    metadata_only,
                    "QUESTION_LICENSE_BLOCKED",
                    "公开网页仅采集已登记的标题、链接及公司索引",
                    409,
                )
                records, cursor = self._metadata_records(source)
            else:
                records, cursor = self._rss_records(source)
            for record in records:
                counts["scanned_count"] += 1
                try:
                    allowed = source["include_json"] or {}
                    labels = list(record.get("company_labels", []))
                    for rule in allowed.get("company_path_rules", []):
                        if re.search(rule["pattern"], company_context(record["path"])):
                            labels.extend(rule["companies"])
                    if not labels:
                        labels = allowed.get("company_labels", [])
                    company_rows = catalog.resolve_companies(self.db, labels) if labels else []
                    if metadata_only:
                        for company in company_rows:
                            if catalog.store_source_entry(self.db, source, record, company):
                                indexed_count += 1
                            else:
                                counts["duplicate_count"] += 1
                        continue
                    from app.modules.question_company_evidence import company_evidence

                    claims = company_evidence(record["text"], catalog.companies(self.db), allowed)
                    for candidate in question_candidates(record["text"], allowed):
                        if (self.chinese_only or self.auto_publish) and not is_chinese_question(candidate):
                            filtered_english += 1
                            continue
                        if self.auto_publish and not is_publishable_prompt(candidate,record["path"],allowed.get("require_company",False)):
                            filtered_invalid_count += 1
                            continue
                        digest = hash_text(candidate)
                        declaration = claims.get(digest)
                        candidate_companies = (
                            catalog.resolve_companies(self.db, declaration["companies"])
                            if declaration
                            else company_rows
                        )
                        association_type = declaration["association_type"] if declaration else "PUBLIC_REPORT"
                        if allowed.get("require_company") and not candidate_companies:
                            continue
                        if allowed.get("company_association_type") == "UNVERIFIED":
                            association_type = "UNVERIFIED"
                        existing = self.db.execute(
                            select(self.items.c.id)
                            .where(self.items.c.normalized_hash == digest)
                            .with_for_update()
                        ).first()
                        if existing:
                            counts["duplicate_count"] += 1
                            self._associate(
                                source, record, existing.id, candidate_companies, candidate, association_type
                            )
                            if self.auto_publish:
                                published_count += catalog.approve_pending_question(self.db,existing.id)
                            continue
                        allowed = source["include_json"] or {}
                        skill_words = set(
                            re.findall(r"[A-Za-z][A-Za-z0-9+#.-]{1,30}|[\u4e00-\u9fff]{2,8}", candidate)
                        )
                        question_id = str(uuid.uuid4())
                        try:
                            with self.db.begin_nested():
                                self.db.execute(
                                    self.items.insert().values(
                                        id=question_id,
                                        question_text=candidate,
                                        question_type="行为面试"
                                        if allowed.get("question_kind") == "BEHAVIORAL"
                                        else classify_question(candidate),
                                        job_families_json=allowed.get(
                                            "job_families", ["BACKEND", "FRONTEND", "TEST", "AI", "SRE"]
                                        ),
                                        skills_json=sorted(skill_words)[:30],
                                        company_labels_json=[],
                                        position_codes_json=[],
                                        knowledge_points_json=sorted(skill_words)[:30],
                                        experience_min_years=None,
                                        experience_max_years=None,
                                        assessment_objective=f"考察{classify_question(candidate)}及相关知识点的理解与实践经验",
                                        reference_answer=None,
                                        scoring_criteria_json=[],
                                        frequency_score=50,
                                        language="zh-CN" if re.search("[\u4e00-\u9fff]", candidate) else "en",
                                        difficulty="UNKNOWN",
                                        normalized_hash=digest,
                                        source_id=source["id"],
                                        source_url=record["url"],
                                        source_path=record["path"],
                                        source_revision=record.get("revision"),
                                        attribution=source["author_name"],
                                        license_type=source["license_type"],
                                        commercial_allowed=True,
                                        attribution_required=source["attribution_required"],
                                        status="ACTIVE",
                                        review_status="PENDING",
                                        created_at=utcnow(),
                                        updated_at=utcnow(),
                                    )
                                )
                        except IntegrityError:
                            existing = self.db.execute(
                                select(self.items.c.id).where(self.items.c.normalized_hash == digest)
                            ).first()
                            if not existing:
                                raise
                            counts["duplicate_count"] += 1
                            self._associate(
                                source, record, existing.id, candidate_companies, candidate, association_type
                            )
                            if self.auto_publish:
                                published_count += catalog.approve_pending_question(self.db,existing.id)
                            continue
                        counts["created_count"] += 1
                        self._associate(
                            source, record, question_id, candidate_companies, candidate, association_type
                        )
                        if self.auto_publish:
                            published_count += catalog.approve_pending_question(self.db,question_id)
                except Exception as exc:
                    counts["failed_count"] += 1
                    errors.append(str(exc)[:180])
            ingestion_failed = counts["failed_count"]
            fetch_errors = cursor.pop("fetch_errors", [])
            counts["failed_count"] += len(fetch_errors)
            errors.extend(fetch_errors)
            cursor["filtered_english_count"] = filtered_english
            cursor["automatic_published_count"] = published_count
            cursor["filtered_invalid_count"] = filtered_invalid_count
            self.db.execute(
                self.sources.update()
                .where(self.sources.c.id == source["id"])
                .values(
                    cursor_json=source["cursor_json"] if ingestion_failed else cursor,
                    last_crawl_at=utcnow(),
                    last_crawl_status="PARTIAL" if counts["failed_count"] else "SUCCEEDED",
                    last_error="; ".join(errors)[:500] or None,
                    updated_at=utcnow(),
                )
            )
            status = "PARTIAL" if counts["failed_count"] else "SUCCEEDED"
        except Exception as exc:
            status, errors = "FAILED", [str(exc)[:300]]
            self.db.execute(
                self.sources.update()
                .where(self.sources.c.id == source["id"])
                .values(
                    last_crawl_at=utcnow(),
                    last_crawl_status="FAILED",
                    last_error=str(exc)[:500],
                    updated_at=utcnow(),
                )
            )
        self.db.execute(
            self.runs.update()
            .where(self.runs.c.id == run_id)
            .values(
                **counts, status=status, error_summary="; ".join(errors)[:1000] or None, finished_at=utcnow()
            )
        )
        return {"run_id": run_id, "source_id": source["id"], "status": status, **counts,
                "indexed_count": indexed_count, "filtered_english_count": filtered_english,
                "automatic_published_count":published_count,"filtered_invalid_count":filtered_invalid_count,"errors": errors}

    def _associate(self, source, record, question_id, companies, question, association_type="PUBLIC_REPORT"):
        if companies:
            catalog.bind_question(self.db, question_id, companies, record["url"], association_type)
            for company in companies:
                catalog.store_source_entry(self.db, source, record, company, question_id)
        codes = question_positions(question, source_position_context(source,record["path"]), source["include_json"] or {})
        catalog.bind_positions(self.db, question_id, codes)

    def _metadata_records(self, source):
        options = source["include_json"] or {}
        # These entries are a curated directory of public URLs; no restricted article body is fetched.
        records = list(options.get("catalog_entries", []))
        for record in records:
            require(
                record.get("url", "").startswith("https://"),
                "QUESTION_SOURCE_INVALID",
                "目录条目必须使用 HTTPS",
                422,
            )
        cursor = dict(source["cursor_json"] or {})
        if source["source_type"] == "WEB" and options.get("web_platform"):
            from app.providers.web_question_indexes import PublicQuestionIndexes

            discovered, cursor = PublicQuestionIndexes(source).records()
            records = list({record["url"]: record for record in [*discovered, *records]}.values())
            records = [{**record, "path": urlparse(record["url"]).path.lstrip("/")} for record in records]
            return records, cursor
        if source["source_type"] != "GITHUB" or not options.get("company_path_rules"):
            return records, cursor
        headers = {"Accept": "application/vnd.github+json"}
        if self.token:
            headers["Authorization"] = f"Bearer {self.token}"
        branch = source["branch"] or "main"
        url = f"https://api.github.com/repos/{source['owner']}/{source['repo']}/git/trees/{quote(branch, safe='')}?recursive=1"
        try:
            tree = self._request(url, headers).json()
        except httpx.HTTPStatusError as exc:
            if records and exc.response.status_code in (403, 429):
                cursor["metadata_note"] = (
                    "GitHub API限流，本轮保存已核验的公司目录链接；后续恢复文件索引增量采集"
                )
                return records, cursor
            raise
        previous = cursor.get("files", {})
        current = dict(previous)
        grouped = {}
        for item in tree.get("tree", []):
            path = item.get("path", "")
            if (
                item.get("type") != "blob"
                or not path.lower().endswith(".md")
                or previous.get(path) == item.get("sha")
            ):
                continue
            labels = [
                label
                for rule in options["company_path_rules"]
                if re.search(rule["pattern"], path)
                for label in rule["companies"]
            ]
            if labels:
                grouped.setdefault(labels[0], []).append((item, labels))
        # Spread the batch across companies so a large first directory cannot starve the rest.
        while grouped and len(records) < 350:
            for key in list(grouped):
                item, labels = grouped[key].pop(0)
                path = item["path"]
                records.append(
                    {
                        "title": path.rsplit("/", 1)[-1].removesuffix(".md"),
                        "path": path,
                        "url": f"https://github.com/{source['owner']}/{source['repo']}/blob/{quote(branch, safe='')}/{quote(path, safe='/')}",
                        "revision": item.get("sha"),
                        "company_labels": labels,
                    }
                )
                current[path] = item.get("sha")
                if not grouped[key]:
                    del grouped[key]
                if len(records) >= 350:
                    break
        cursor.update(files=current, tree_sha=tree.get("sha"))
        cursor.pop("metadata_note", None)
        return records, cursor

    def _github_license(self, source):
        headers = {"Accept": "application/vnd.github+json"}
        if self.token:
            headers["Authorization"] = f"Bearer {self.token}"
        data = self._request(
            f"https://api.github.com/repos/{source['owner']}/{source['repo']}", headers
        ).json()
        license_data = data.get("license") or {}
        return license_data.get("spdx_id", "NOASSERTION")

    def _github_records(self, source):
        headers = {"Accept": "application/vnd.github+json"}
        if self.token:
            headers["Authorization"] = f"Bearer {self.token}"
        base = f"https://api.github.com/repos/{source['owner']}/{source['repo']}"
        branch = source["branch"] or "main"
        tree = self._request(f"{base}/git/trees/{branch}?recursive=1", headers).json()
        include = (source["include_json"] or {}).get("include", ["*.md"])
        exclude = (source["include_json"] or {}).get("exclude", [])
        previous = (source["cursor_json"] or {}).get("files", {})
        current = {}
        records, limit = [], 40
        for item in tree.get("tree", []):
            path = item.get("path", "")
            if (
                item.get("type") != "blob"
                or not any(re.search(pat.replace("*", ".*"), path) for pat in include)
                or any(re.search(pat.replace("*", ".*"), path) for pat in exclude)
            ):
                continue
            if path.lower().endswith(("license", "license.md", "license.txt", "notice", "notice.md")):
                continue
            current[path] = item.get("sha")
            if previous.get(path) == item.get("sha"):
                continue
            # Public raw downloads avoid spending one REST API request per document.
            # Check the Git blob hash so a moving branch cannot mix source revisions.
            raw_url = (
                f"https://raw.githubusercontent.com/{source['owner']}/{source['repo']}/"
                f"{quote(branch, safe='')}/{quote(path, safe='/')}"
            )
            raw = self._request(raw_url).content
            blob_hash = hashlib.sha1(b"blob " + str(len(raw)).encode() + b"\0" + raw).hexdigest()
            require(
                blob_hash == item.get("sha"),
                "QUESTION_SOURCE_CHANGED",
                "来源文件在采集期间发生变化，请重新执行采集",
                409,
            )
            text = raw.decode("utf-8", errors="replace")
            if text:
                records.append(
                    {
                        "text": text,
                        "url": f"https://github.com/{source['owner']}/{source['repo']}/blob/{quote(branch, safe='')}/{quote(path, safe='/')}",
                        "path": path,
                        "revision": item["sha"],
                    }
                )
            if len(records) >= limit:
                break
        return records, {"tree_sha": tree.get("sha"), "branch": branch, "files": current}

    def _rss_records(self, source):
        response = self._request(source["source_url"])
        root = ET.fromstring(response.content)
        records = []
        previous = set((source["cursor_json"] or {}).get("guids", []))
        for item in [*root.findall(".//item"), *root.findall(".//{*}entry")]:
            atom = item.tag.endswith("entry")
            atom_link = item.find("{*}link") if atom else None
            guid = (
                item.findtext("guid")
                or item.findtext("{*}id")
                or item.findtext("link")
                or (atom_link.get("href") if atom_link is not None else "")
                or ""
            ).strip()
            link = (
                (atom_link.get("href") if atom_link is not None else "") or item.findtext("link") or guid
            ).strip()
            description = (
                item.findtext("description")
                or item.findtext("{*}summary")
                or item.findtext("{*}content")
                or ""
            )
            # Keep block boundaries: flattening a whole feed entry loses question headings.
            text = re.sub(r"</(?:p|li|h[1-6]|div)>|<br\s*/?>", "\n", description, flags=re.I)
            text = re.sub(r"<[^>]+>", " ", text)
            title = item.findtext("title") or item.findtext("{*}title") or ""
            if guid and text.strip() and guid not in previous:
                records.append(
                    {"text": text, "url": link, "path": title or guid, "guid": guid,
                     "title": title, "revision": item.findtext("pubDate")}
                )
        return records, {
            "etag": response.headers.get("etag"),
            "last_modified": response.headers.get("last-modified"),
            "guids": list(dict.fromkeys([*(source["cursor_json"] or {}).get("guids", []),
                                         *[r["guid"] for r in records]]))[-1000:],
        }

    def match(
        self, job_title, job_profile, career, language, previous=(), limit=20, seniority="", difficulty=""
    ):
        from app.db.models import Base

        table = Base.metadata.tables["question_items"]
        applicable_positions = recruitment_positions(job_title, job_profile)
        sources = Base.metadata.tables["question_sources"]
        rows = (
            self.db.execute(
                select(table)
                .where(
                    table.c.status == "ACTIVE",
                    table.c.review_status == "APPROVED",
                    table.c.commercial_allowed.is_(True),
                    or_(
                        table.c.id.in_(catalog.position_filter(applicable_positions)),
                        and_(
                            table.c.id.in_(catalog.position_filter(["GENERAL"])),
                            table.c.question_type == "行为面试",
                        ),
                    ),
                    table.c.source_id.in_(
                        select(sources.c.id).where(
                            sources.c.permission_status.in_(["AUTHORIZED", "OPEN_LICENSE"]),
                            sources.c.commercial_allowed.is_(True),
                        )
                    ),
                    table.c.language.in_([language, "zh-CN" if language == "zh-CN" else "en"]),
                )
                .limit(500)
            )
            .mappings()
            .all()
        )
        context = " ".join(
            [
                job_title,
                seniority,
                str(job_profile),
                str(career.get("resume", {})),
                str(career.get("recent_employers", [])),
                str(career.get("experience_context", "")),
            ]
        ).casefold()
        prev_hashes = {hash_text(re.sub(r"\n\n（题目来源：[\s\S]*?）$", "", q).strip()) for q in previous}
        associations = catalog.question_associations(self.db, [row["id"] for row in rows]) if rows else {}
        ranked = []
        for row in rows:
            row = dict(row)
            row["company_labels_json"] = sorted(
                {
                    entry["company_name"]
                    for entry in associations.get(row["id"], [])
                    if entry["association_type"] != "UNVERIFIED"
                }
            )
            if hash_text(row["question_text"]) in prev_hashes:
                continue
            tags = " ".join(
                (row["skills_json"] or [])
                + (row["knowledge_points_json"] or [])
                + (row["job_families_json"] or [])
                + (row["company_labels_json"] or [])
                + (row["position_codes_json"] or [])
            ).casefold()
            terms = set(re.findall(r"[a-z][a-z0-9+#.-]{1,}|[\u4e00-\u9fff]{2,8}", context))
            score = sum(2 for term in terms if term in tags) + sum(
                1 for term in terms if term in row["question_text"].casefold()
            )
            if row["difficulty"] == difficulty:
                score += 2
            ranked.append((score, row))
        return [
            dict(row)
            for score, row in sorted(ranked, key=lambda x: (x[0], x[1]["frequency_score"]), reverse=True)[
                :limit
            ]
            if score > 0
        ]
