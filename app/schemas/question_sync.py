"""Strict public-data-only contract for collector delivery, protocol version 1."""

import hashlib
import json
from typing import Annotated, Literal, Optional, Union
from urllib.parse import urlsplit
from uuid import UUID

from pydantic import BaseModel, ConfigDict, Field, field_validator, model_validator

Digest = Annotated[str, Field(pattern=r"^[a-f0-9]{64}$")]
Code = Annotated[str, Field(pattern=r"^[A-Z0-9_]{1,40}$")]
Label = Annotated[str, Field(max_length=120)]


def digest(value):
    return hashlib.sha256(
        json.dumps(value, ensure_ascii=False, sort_keys=True, separators=(",", ":")).encode()
    ).hexdigest()


def url_hash(url):
    return hashlib.sha256(url.strip().casefold().encode()).hexdigest()


class Strict(BaseModel):
    model_config = ConfigDict(extra="forbid", hide_input_in_errors=True)


class SourceData(Strict):
    name: str = Field(min_length=1, max_length=200)
    author_name: str = Field(min_length=1, max_length=200)
    source_type: Literal["GITHUB", "RSS", "WEB"]
    source_url: str = Field(max_length=1000)
    source_url_hash: Digest
    branch: Optional[str] = Field(None, max_length=150)
    permission_status: Literal["OPEN_LICENSE", "AUTHORIZED", "METADATA_ONLY", "PENDING", "RESTRICTED"]
    license_type: str = Field(min_length=1, max_length=100)
    commercial_allowed: bool
    attribution_required: bool

    @model_validator(mode="after")
    def valid_source(self):
        parsed = urlsplit(self.source_url)
        if (
            parsed.scheme != "https"
            or not parsed.hostname
            or parsed.username
            or parsed.password
            or parsed.query
            or parsed.fragment
            or url_hash(self.source_url) != self.source_url_hash
        ):
            raise ValueError("来源URL或来源哈希不合法")
        if self.source_type == "GITHUB" and (
            parsed.hostname != "github.com" or len(parsed.path.strip("/").split("/")) != 2
        ):
            raise ValueError("GitHub来源必须是仓库根地址")
        return self


class CompanyData(Strict):
    code: Code
    name: str = Field(min_length=1, max_length=100)
    full_name: str = Field(max_length=200)
    aliases_json: list[Label] = Field(max_length=50)
    website_url: str = Field(max_length=1000)
    logo_url: Optional[str] = Field(None, max_length=1000)
    industry: str = Field(max_length=100)
    description: str = Field(max_length=10000)
    status: Literal["ACTIVE", "HIDDEN"]
    sort_order: int


class PositionData(Strict):
    code: Code
    name: str = Field(min_length=1, max_length=100)
    family: Literal["BACKEND", "FRONTEND", "TEST", "AI", "SRE", "CPP", "GENERAL"]
    description: str = Field(max_length=500)
    status: Literal["ACTIVE", "HIDDEN"]
    sort_order: int


class CompanyLink(Strict):
    code: Code
    association_type: Literal["PUBLIC_REPORT", "OFFICIAL", "UNVERIFIED"]
    evidence_url: str = Field(max_length=1500)


class QuestionData(Strict):
    normalized_hash: Digest
    source_url_hash: Digest
    question_text: str = Field(min_length=6, max_length=10000)
    question_type: str = Field(max_length=80)
    skills_json: list[Label] = Field(max_length=50)
    knowledge_points_json: list[Label] = Field(max_length=50)
    experience_min_years: Optional[int] = Field(None, ge=0, le=100)
    experience_max_years: Optional[int] = Field(None, ge=0, le=100)
    assessment_objective: str = Field(max_length=500)
    reference_answer: Optional[str] = Field(None, max_length=50000)
    scoring_criteria_json: list[dict] = Field(max_length=30)
    frequency_score: int = Field(ge=0, le=100)
    language: str = Field(max_length=12)
    difficulty: Literal["EASY", "MEDIUM", "HARD", "UNKNOWN"]
    source_url: str = Field(max_length=1500)
    source_path: str = Field(max_length=1000)
    source_revision: Optional[str] = Field(None, max_length=100)
    attribution: str = Field(max_length=300)
    license_type: str = Field(max_length=100)
    commercial_allowed: bool
    attribution_required: bool
    status: Literal["ACTIVE", "RESTRICTED", "REJECTED"]
    review_status: Literal["PENDING", "APPROVED", "REJECTED"]
    positions: list[Code] = Field(max_length=100)
    companies: list[CompanyLink] = Field(max_length=100)

    @model_validator(mode="after")
    def valid_question(self):
        from app.modules.question_bank import hash_text

        if hash_text(self.question_text) != self.normalized_hash:
            raise ValueError("题目规范化哈希与正文不一致")
        if len(set(self.positions)) != len(self.positions) or len({c.code for c in self.companies}) != len(
            self.companies
        ):
            raise ValueError("关联岗位或公司重复")
        return self


class EntryData(Strict):
    source_url_hash: Digest
    company_code: Code
    question_hash: Optional[Digest] = None
    title: str = Field(max_length=500)
    source_url: str = Field(max_length=1500)
    source_path: str = Field(max_length=1000)
    source_revision: Optional[str] = Field(None, max_length=100)
    content_scope: Literal["METADATA_ONLY", "QUESTION_TEXT"]
    license_type: str = Field(max_length=100)
    attribution: str = Field(max_length=300)

    @model_validator(mode="after")
    def valid_scope(self):
        if (self.question_hash is None) != (self.content_scope == "METADATA_ONLY"):
            raise ValueError("来源索引与题目正文范围不一致")
        return self


class SourceRecord(Strict):
    kind: Literal["SOURCE"]
    data: SourceData


class CompanyRecord(Strict):
    kind: Literal["COMPANY"]
    data: CompanyData


class PositionRecord(Strict):
    kind: Literal["POSITION"]
    data: PositionData


class QuestionRecord(Strict):
    kind: Literal["QUESTION"]
    data: QuestionData


class EntryRecord(Strict):
    kind: Literal["ENTRY"]
    data: EntryData


Record = Annotated[
    Union[SourceRecord, CompanyRecord, PositionRecord, QuestionRecord, EntryRecord],
    Field(discriminator="kind"),
]


def entity_key(record):
    value = record.model_dump() if isinstance(record, BaseModel) else record
    kind, data = value["kind"], value["data"]
    key = data.get("code") or data.get("normalized_hash") or data.get("source_url_hash")
    if kind == "ENTRY":
        key = digest(
            [data["source_url_hash"], data["company_code"], data.get("question_hash"), data["source_path"]]
        )
    return kind + ":" + key


class SyncBatch(Strict):
    protocol_version: Literal[1] = 1
    batch_id: str
    records: list[Record] = Field(min_length=1, max_length=100)

    @field_validator("batch_id")
    @classmethod
    def valid_id(cls, value):
        return str(UUID(value))

    @model_validator(mode="after")
    def unique_records(self):
        keys = [entity_key(record) for record in self.records]
        if len(set(keys)) != len(keys):
            raise ValueError("同一批次实体重复")
        return self


class EntityReceipt(Strict):
    entity_key: str = Field(max_length=120)
    payload_hash: Digest
    status: Literal["APPLIED", "PRESERVED", "CONFLICT"]


class BatchReceipt(Strict):
    batch_id: str
    request_hash: Digest
    results: list[EntityReceipt] = Field(min_length=1, max_length=100)
