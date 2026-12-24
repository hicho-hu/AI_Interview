from typing import Annotated, Literal, Optional

from pydantic import Field, StringConstraints, model_validator

from app.schemas.contracts import DTO, Text

Role = Literal["SUPER_ADMIN", "OPERATIONS", "SUPPORT", "QUALITY", "FINANCE", "AUDITOR"]


class AdminLogin(DTO):
    login_name: Text = Field(max_length=80)
    password: str = Field(min_length=1, max_length=256)
    mfa_code: Optional[str] = Field(None, pattern=r"^\d{6}$")


class Reason(DTO):
    reason: Annotated[str, StringConstraints(strip_whitespace=True, min_length=5, max_length=500)]


class QuestionSourceCreate(DTO):
    name: Text = Field(max_length=200)
    author_name: Text = Field(max_length=200)
    source_type: Literal["GITHUB", "RSS", "WEB"]
    source_url: Text = Field(max_length=1000)
    branch: Optional[str] = Field(None, max_length=150)
    include_json: dict = Field(default_factory=dict)
    permission_status: Literal["AUTHORIZED", "OPEN_LICENSE", "METADATA_ONLY", "PENDING", "RESTRICTED"]
    license_type: str = Field("UNKNOWN", max_length=100)
    commercial_allowed: bool = False
    attribution_required: bool = True
    enabled: bool = True


class QuestionSourcePatch(DTO):
    name: Optional[Text] = Field(None, max_length=200)
    author_name: Optional[Text] = Field(None, max_length=200)
    include_json: Optional[dict] = None
    permission_status: Optional[
        Literal["AUTHORIZED", "OPEN_LICENSE", "METADATA_ONLY", "PENDING", "RESTRICTED"]
    ] = None
    license_type: Optional[str] = Field(None, max_length=100)
    commercial_allowed: Optional[bool] = None
    attribution_required: Optional[bool] = None
    enabled: Optional[bool] = None
    branch: Optional[str] = Field(None, max_length=150)


class CompanyInput(DTO):
    code: Text = Field(max_length=40, pattern=r"^[A-Z][A-Z0-9_]+$")
    name: Text = Field(max_length=100)
    full_name: Text = Field(max_length=200)
    aliases_json: list[str] = Field(default_factory=list, max_length=30)
    website_url: str = Field(max_length=1000, pattern=r"^https://")
    logo_url: Optional[str] = Field(None, max_length=1000, pattern=r"^https://")
    industry: str = Field("", max_length=100)
    description: str = Field("", max_length=3000)
    status: Literal["ACTIVE", "HIDDEN"] = "ACTIVE"
    sort_order: int = Field(0, ge=0, le=100000)


class QuestionCompanyInput(DTO):
    company_ids: list[str] = Field(max_length=30)
    evidence_url: str = Field(max_length=1500, pattern=r"^https://")
    association_type: Literal["PUBLIC_REPORT", "OFFICIAL", "UNVERIFIED"] = "PUBLIC_REPORT"


class QuestionPositionInput(DTO):
    position_codes: list[str] = Field(min_length=1, max_length=30)


class QuestionCatalogInput(QuestionCompanyInput):
    position_codes: list[str] = Field(min_length=1, max_length=30)


class AdminCreate(DTO):
    login_name: Text = Field(pattern=r"^[a-zA-Z0-9_.-]{3,80}$")
    display_name: Text = Field(max_length=80)
    password: str = Field(min_length=12, max_length=128)
    role: Role


class AdminUpdate(Reason):
    status: Literal["ACTIVE", "DISABLED"]
    role: Role


class UserStatus(Reason):
    status: Literal["ACTIVE", "FROZEN"]


class EntitlementGrant(Reason):
    quantity: int = Field(ge=1, le=1000)
    ticket: str = Field("", max_length=100)
    mode: Literal["TEXT", "VOICE", "VIDEO", "UNIVERSAL", "VIP"] = "UNIVERSAL"


class ModeCredits(DTO):
    TEXT: int = Field(0, ge=0, le=10000)
    VOICE: int = Field(0, ge=0, le=10000)
    VIDEO: int = Field(0, ge=0, le=10000)


class ProductInput(Reason):
    code: Text = Field(pattern=r"^[A-Z][A-Z0-9_]{1,39}$")
    name: Text = Field(max_length=100)
    kind: Literal["SINGLE", "MONTH", "QUARTER", "YEAR", "PACK"]
    amount_minor: int = Field(ge=1, le=100000000)
    original_minor: int = Field(ge=1, le=100000000)
    credits: Optional[int] = Field(None, ge=0, le=10000)
    interview_credits: Optional[ModeCredits] = None
    vip_days: int = Field(0, ge=0, le=3650)
    new_user_only: bool = False
    new_user_window_days: int = Field(7, ge=1, le=365)
    validity_days: int = Field(ge=1, le=3650)
    description: str = Field("", max_length=500)

    @model_validator(mode="after")
    def prices(self):
        if self.interview_credits is not None:
            total = sum(self.interview_credits.model_dump().values())
            if not 0 <= total <= 10000 or (not total and not self.vip_days):
                raise ValueError("套餐须包含面试次数或VIP有效天数")
            if self.credits is not None and self.credits != total:
                raise ValueError("套餐总次数必须等于各面试类型次数之和")
            self.credits = total
        elif self.credits is None and self.vip_days:
            self.credits = 0
        elif self.credits is None:
            raise ValueError("请设置面试类型次数")
        if not self.credits and not self.vip_days:
            raise ValueError("套餐须包含面试次数或VIP有效天数")
        if self.original_minor < self.amount_minor:
            raise ValueError("原价不能小于售价")
        return self


class ProductUpdate(ProductInput):
    """Edits an unpublished product draft without changing its SKU or version."""


class PaymentInput(Reason):
    environment: Literal["sandbox", "production"] = "sandbox"
    merchant_id: Text = Field(max_length=120)
    app_id: Text = Field(max_length=120)
    secret_ref: Text = Field(pattern=r"^(kms|secrets|vault|env)://[a-zA-Z0-9/_.:-]{3,200}$")
    notify_url: Text = Field(pattern=r"^https://[^\s]{5,450}$")
    enabled: bool = False
    app_id_bound: bool = False
    modes: list[Literal["NATIVE", "JSAPI"]] = Field(default_factory=lambda: ["NATIVE", "JSAPI"], min_length=1, max_length=2)


class RefundInput(Reason):
    order_id: Text = Field(max_length=36)


class QualityInput(Reason):
    interview_id: Text = Field(max_length=36)
    assignee_id: Text = Field(max_length=36)


class QualityUpdate(DTO):
    status: Literal["PENDING", "IN_REVIEW", "COMPLETED", "NEEDS_FIX"]
    tags: list[
        Literal["ASR_ERROR", "REPEATED_QUESTION", "OFF_TOPIC", "NO_EVIDENCE", "REPORT_FAILED", "OTHER"]
    ] = Field(default_factory=list, max_length=6)
    conclusion: Annotated[str, StringConstraints(strip_whitespace=True, min_length=5, max_length=2000)]


class ReconciliationRow(DTO):
    order_id: Text = Field(max_length=36)
    amount_minor: int = Field(ge=0, le=100000000)
    status: Literal["PAID", "REFUNDED"]


class ReconciliationInput(Reason):
    channel: Literal["WECHAT", "ALIPAY", "DEV"]
    bill_date: Text = Field(pattern=r"^\d{4}-\d{2}-\d{2}$")
    rows: list[ReconciliationRow] = Field(min_length=1, max_length=5000)


class MFAConfirm(DTO):
    secret: Text = Field(pattern=r"^[A-Z2-7]{32}$")
    code: Text = Field(pattern=r"^\d{6}$")
