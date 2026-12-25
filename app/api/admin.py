from datetime import date
from typing import Optional

from fastapi import APIRouter, Depends, Header, Query, Request
from sqlalchemy import String, cast, or_, select

from app.api.dependencies import db_session, ok
from app.core.errors import BusinessError, require
from app.core.security import utcnow
from app.db.admin_models import (
    AdminAudit,
    AdminUser,
    Product,
    QualityReview,
    Reconciliation,
    ReconciliationItem,
    RefundRequest,
)
from app.db.admin_repository import (
    fields,
    interview_list,
    listing,
    user_list,
    with_resource_uids,
    with_user_uids,
)
from app.db.models import Order, User
from app.db.user_repository import numeric_uid
from app.modules.admin.auth import AdminAuth
from app.modules.admin.metrics import Metrics
from app.modules.admin.security import PERMISSIONS, ROLE_LABELS, permits
from app.modules.admin.service import (
    ORDER_FIELDS,
    PRODUCT_FIELDS,
    QUALITY_FIELDS,
    AdminService,
)
from app.modules.billing.service import BillingService
from app.modules.media.storage_status import storage_status
from app.schemas import admin as schema
from app.schemas.contracts import Envelope
from app.schemas.question_practice import PracticeRulesUpdate

router = APIRouter(prefix="/admin", tags=["运营管理后台"])


def current_admin(
    request: Request, authorization: str = Header(""), db=Depends(db_session, scope="function")
):
    require(authorization.startswith("Bearer "), "ADMIN_UNAUTHORIZED", "请登录管理后台", 401)
    auth = AdminAuth(request.app.state.runtime, db, request)
    admin, session = auth.authenticate(authorization[7:])
    request.state.admin_session = session
    return admin


def access(permission):
    def dependency(request: Request, admin=Depends(current_admin)):
        if not permits(admin, permission):
            with request.app.state.runtime.db.session() as log_db:
                AdminAuth(request.app.state.runtime, log_db, request).audit(
                    admin.id, "ACCESS_DENIED", permission, result="DENIED"
                )
            require(False, "ADMIN_FORBIDDEN", "当前角色没有该操作权限", 403)
        return admin

    return dependency


def svc(request: Request, db=Depends(db_session, scope="function"), admin=Depends(current_admin)):
    return AdminService(request.app.state.runtime, db, admin, request)


@router.get("/experience-feedback", response_model=Envelope, dependencies=[Depends(access("question:read"))])
def experience_feedback(request: Request, page: int = Query(1, ge=1), page_size: int = Query(20, ge=1, le=100), service=Depends(svc)):
    from app.db import experience_feedback_repository as repository
    from app.modules.experience.service import ExperienceService

    rows, total = repository.listing(service.db, page, page_size)
    renderer = ExperienceService(service.rt, service.db)
    return ok(request, {"items": [renderer.view(row) for row in rows], "total": total, "page": page, "page_size": page_size})


@router.get(
    "/question-bank/practice-rules", response_model=Envelope, dependencies=[Depends(access("question:read"))]
)
def practice_rules(request: Request, service=Depends(svc)):
    from app.modules.question_practice.entitlements import PracticeEntitlements

    return ok(request, PracticeEntitlements(service.rt, service.db).rules())


@router.get("/question-bank/collection", response_model=Envelope, dependencies=[Depends(access("question:read"))])
def question_collection_status(request: Request):
    from app.modules.question_collection import QuestionCollectionService

    return ok(request, QuestionCollectionService(request.app.state.runtime).status())


@router.get("/question-bank/sync", response_model=Envelope, dependencies=[Depends(access("question:read"))])
def question_sync_status(request: Request):
    from app.modules.question_sync import QuestionSyncSender

    return ok(request,QuestionSyncSender(request.app.state.runtime).status())


@router.put(
    "/question-bank/practice-rules", response_model=Envelope, dependencies=[Depends(access("question:write"))]
)
def configure_practice_rules(
    data: PracticeRulesUpdate, request: Request, idempotency_key: str = Header(...), service=Depends(svc)
):
    from app.modules.question_practice.entitlements import PracticeEntitlements

    def configure():
        result = PracticeEntitlements(service.rt, service.db).configure(data)
        service.audit("PRACTICE_RULES_UPDATED", "default", data.reason)
        return result

    return ok(request, service.idem("practice:rules", idempotency_key, data.model_dump(), configure))


@router.get("/storage/status", response_model=Envelope, dependencies=[Depends(access("system:read"))])
def storage_configuration(request: Request, probe: bool = False):
    return ok(request, storage_status(request.app.state.runtime, probe))


@router.get(
    "/question-bank/sources", response_model=Envelope, dependencies=[Depends(access("question:read"))]
)
def question_sources(request: Request, service=Depends(svc)):
    from app.modules.question_bank import QuestionBankService

    return ok(request, QuestionBankService(service.db, service.rt.settings.github_token).list_sources())


@router.post(
    "/question-bank/sources", response_model=Envelope, dependencies=[Depends(access("question:write"))]
)
def question_source_create(data: schema.QuestionSourceCreate, request: Request, service=Depends(svc)):
    from app.modules.question_bank import QuestionBankService

    result = QuestionBankService(service.db, service.rt.settings.github_token).add_source(data.model_dump())
    service.audit("QUESTION_SOURCE_CREATE", result["id"])
    return ok(request, result)


@router.patch(
    "/question-bank/sources/{source_id}",
    response_model=Envelope,
    dependencies=[Depends(access("question:write"))],
)
def question_source_update(
    source_id: str, data: schema.QuestionSourcePatch, request: Request, service=Depends(svc)
):
    from app.modules.question_bank import QuestionBankService

    result = QuestionBankService(service.db, service.rt.settings.github_token).update_source(
        source_id, data.model_dump(exclude_unset=True, exclude_none=True)
    )
    service.audit("QUESTION_SOURCE_UPDATE", source_id)
    return ok(request, result)


@router.post(
    "/question-bank/sources/{source_id}/crawl",
    response_model=Envelope,
    dependencies=[Depends(access("question:write"))],
)
def question_source_crawl(source_id: str, request: Request, service=Depends(svc)):
    from app.db.models import Base

    source_table = Base.metadata.tables["question_sources"]
    require(
        service.db.execute(select(source_table.c.id).where(source_table.c.id == source_id)).first(),
        "QUESTION_SOURCE_NOT_FOUND",
        "题库来源不存在",
        404,
    )
    from app.workers.celery_app import crawl_question_source

    task = crawl_question_source.delay(source_id)
    service.audit("QUESTION_SOURCE_CRAWL", source_id)
    return ok(request, {"task_id": task.id, "status": "QUEUED"})


@router.get("/question-bank/items", response_model=Envelope, dependencies=[Depends(access("question:read"))])
def question_items(
    request: Request,
    page: int = Query(1, ge=1),
    page_size: int = Query(30, ge=1, le=100),
    status: str = Query("ACTIVE", pattern="^(ACTIVE|RESTRICTED|REJECTED)$"),
    company_id: str = "",
    position_code: str = "",
    service=Depends(svc),
):
    from app.modules.question_bank import QuestionBankService

    return ok(
        request,
        QuestionBankService(service.db, service.rt.settings.github_token).list_items(
            page, page_size, status, company_id, position_code
        ),
    )


@router.get(
    "/question-bank/companies", response_model=Envelope, dependencies=[Depends(access("question:read"))]
)
def question_companies(request: Request, service=Depends(svc)):
    from app.modules.question_companies import CompanyService

    return ok(request, CompanyService(service.db).list())


@router.post(
    "/question-bank/companies", response_model=Envelope, dependencies=[Depends(access("question:write"))]
)
def question_company_create(data: schema.CompanyInput, request: Request, service=Depends(svc)):
    from app.modules.question_companies import CompanyService

    result = CompanyService(service.db).save(data.model_dump())
    service.audit("QUESTION_COMPANY_CREATE", result["id"])
    return ok(request, result)


@router.put(
    "/question-bank/companies/{company_id}",
    response_model=Envelope,
    dependencies=[Depends(access("question:write"))],
)
def question_company_update(
    company_id: str, data: schema.CompanyInput, request: Request, service=Depends(svc)
):
    from app.modules.question_companies import CompanyService

    result = CompanyService(service.db).save(data.model_dump(), company_id)
    service.audit("QUESTION_COMPANY_UPDATE", company_id)
    return ok(request, result)


@router.put(
    "/question-bank/items/{item_id}/companies",
    response_model=Envelope,
    dependencies=[Depends(access("question:write"))],
)
def question_company_bind(
    item_id: str, data: schema.QuestionCompanyInput, request: Request, service=Depends(svc)
):
    from app.modules.question_companies import CompanyService

    result = CompanyService(service.db).bind(item_id, **data.model_dump())
    service.audit("QUESTION_COMPANY_BIND", item_id)
    return ok(request, result)


@router.get(
    "/question-bank/positions", response_model=Envelope, dependencies=[Depends(access("question:read"))]
)
def question_positions(request: Request, service=Depends(svc)):
    from app.db import question_bank_repository as repo

    return ok(request, repo.positions(service.db))


@router.put(
    "/question-bank/items/{item_id}/positions",
    response_model=Envelope,
    dependencies=[Depends(access("question:write"))],
)
def question_position_bind(
    item_id: str, data: schema.QuestionPositionInput, request: Request, service=Depends(svc)
):
    from app.modules.question_companies import CompanyService

    result = CompanyService(service.db).bind_positions(item_id, data.position_codes)
    service.audit("QUESTION_POSITION_BIND", item_id)
    return ok(request, result)


@router.put(
    "/question-bank/items/{item_id}/catalog",
    response_model=Envelope,
    dependencies=[Depends(access("question:write"))],
)
def question_catalog_bind(
    item_id: str, data: schema.QuestionCatalogInput, request: Request, service=Depends(svc)
):
    from app.modules.question_companies import CompanyService

    catalog = CompanyService(service.db)
    catalog.bind_positions(item_id, data.position_codes)
    result = catalog.bind(item_id, data.company_ids, data.evidence_url, data.association_type)
    service.audit("QUESTION_CATALOG_BIND", item_id)
    return ok(request, {**result, "position_codes": data.position_codes})


@router.get(
    "/question-bank/source-entries", response_model=Envelope, dependencies=[Depends(access("question:read"))]
)
def question_source_entries(
    request: Request,
    company_id: str = "",
    page: int = Query(1, ge=1),
    page_size: int = Query(30, ge=1, le=100),
    service=Depends(svc),
):
    from app.db import question_bank_repository as repo

    return ok(request, repo.source_entries(service.db, company_id, page, page_size))


@router.get("/question-bank/runs", response_model=Envelope, dependencies=[Depends(access("question:read"))])
def question_crawl_runs(
    request: Request,
    source_id: Optional[str] = None,
    page: int = Query(1, ge=1),
    page_size: int = Query(30, ge=1, le=100),
    service=Depends(svc),
):
    from app.db.models import Base

    table = Base.metadata.tables["question_crawl_runs"]
    query = select(table).order_by(table.c.started_at.desc())
    if source_id:
        query = query.where(table.c.source_id == source_id)
    rows = service.db.execute(query.offset((page - 1) * page_size).limit(page_size)).mappings()
    return ok(request, [dict(row) for row in rows])


@router.patch(
    "/question-bank/items/{item_id}/review",
    response_model=Envelope,
    dependencies=[Depends(access("question:write"))],
)
def question_item_review(item_id: str, approved: bool, request: Request, service=Depends(svc)):
    from app.db.models import Base

    table = Base.metadata.tables["question_items"]
    result = service.db.execute(
        table.update()
        .where(table.c.id == item_id)
        .values(
            review_status="APPROVED" if approved else "REJECTED",
            status="ACTIVE" if approved else "REJECTED",
            updated_at=utcnow(),
        )
    )
    require(result.rowcount == 1, "QUESTION_NOT_FOUND", "题目不存在", 404)
    service.audit("QUESTION_REVIEW", item_id, reason="APPROVED" if approved else "REJECTED")
    return ok(request, {"id": item_id, "review_status": "APPROVED" if approved else "REJECTED"})


def sensitive_review(service, resource_id, operation):
    try:
        return operation()
    except BusinessError as exc:
        with service.rt.db.session() as log_db:
            AdminAuth(service.rt, log_db, service.request).audit(
                service.admin.id, "SENSITIVE_REVIEW_DENIED", resource_id, exc.code, result="DENIED"
            )
        raise


def paging(page: int = Query(1, ge=1), page_size: int = Query(20, ge=1, le=100)):
    return {"page": page, "page_size": page_size}


def metrics(
    start: Optional[date] = None,
    end: Optional[date] = None,
    timezone: str = "Asia/Shanghai",
    db=Depends(db_session, scope="function"),
):
    return Metrics(db, start, end, timezone)


@router.get("/realtime-quality", response_model=Envelope, dependencies=[Depends(access("ai:read"))])
def realtime_quality(request: Request, window=Depends(metrics)):
    from app.modules.interview.metrics import summary

    return ok(request, {**summary(window.db, window.start, window.end), **window.meta()})


@router.post("/auth/login", response_model=Envelope)
def login(data: schema.AdminLogin, request: Request, db=Depends(db_session, scope="function")):
    return ok(request, AdminAuth(request.app.state.runtime, db, request).login(data))


@router.get("/auth/me", response_model=Envelope)
def me(request: Request, admin=Depends(current_admin)):
    return ok(
        request, {**AdminAuth.view(admin), "environment": request.app.state.runtime.settings.environment}
    )


@router.post("/auth/logout", response_model=Envelope)
def logout(request: Request, service=Depends(svc)):
    request.state.admin_session.revoked_at = utcnow()
    service.audit("LOGOUT", service.admin.id)
    return ok(request, {"logged_out": True})


@router.post("/auth/mfa/setup", response_model=Envelope)
def setup(request: Request, service=Depends(svc)):
    return ok(request, service.auth.mfa_setup(service.admin))


@router.post("/auth/mfa/confirm", response_model=Envelope)
def confirm(data: schema.MFAConfirm, request: Request, service=Depends(svc)):
    return ok(request, service.auth.mfa_confirm(service.admin, data))


@router.get("/dashboard/overview", response_model=Envelope, dependencies=[Depends(access("dashboard:read"))])
def overview(request: Request, m=Depends(metrics)):
    return ok(request, m.overview())


@router.get("/dashboard/trends", response_model=Envelope, dependencies=[Depends(access("dashboard:read"))])
def trends(request: Request, m=Depends(metrics)):
    return ok(request, m.trends())


@router.get("/users", response_model=Envelope, dependencies=[Depends(access("user:read"))])
def users(
    request: Request,
    q: str = Query("", max_length=120),
    status: str = "",
    p=Depends(paging),
    service=Depends(svc),
):
    return ok(request, user_list(service.db, q, status, **p))


@router.get("/users/{uid}", response_model=Envelope, dependencies=[Depends(access("user:read"))])
def user(request: Request, uid: str, service=Depends(svc)):
    return ok(request, service.user_detail(uid))


@router.patch("/users/{uid}/status", response_model=Envelope, dependencies=[Depends(access("user:update"))])
def status(
    request: Request,
    uid: str,
    data: schema.UserStatus,
    idempotency_key: str = Header(...),
    service=Depends(svc),
):
    uid = service.get(User, uid).id
    return ok(
        request,
        service.idem(
            "user:status:" + uid, idempotency_key, data.model_dump(), lambda: service.user_status(uid, data)
        ),
    )


@router.post(
    "/users/{uid}/entitlements", response_model=Envelope, dependencies=[Depends(access("entitlement:grant"))]
)
def grant(
    request: Request,
    uid: str,
    data: schema.EntitlementGrant,
    idempotency_key: str = Header(...),
    service=Depends(svc),
):
    uid = service.get(User, uid).id
    return ok(
        request,
        service.idem(
            "user:grant:direct:" + uid, idempotency_key, data.model_dump(), lambda: service.grant(uid, data)
        ),
    )


@router.get("/interviews", response_model=Envelope, dependencies=[Depends(access("interview:read"))])
def interviews(
    request: Request,
    q: str = Query("", max_length=120),
    status: str = "",
    mode: str = "",
    p=Depends(paging),
    service=Depends(svc),
):
    return ok(request, interview_list(service.db, q, status, mode, **p))


@router.get("/interviews/{iid}", response_model=Envelope, dependencies=[Depends(access("interview:read"))])
def interview(request: Request, iid: str, service=Depends(svc)):
    return ok(request, service.interview_detail(iid))


@router.post(
    "/interviews/{iid}/review", response_model=Envelope, dependencies=[Depends(access("interview:content"))]
)
def review_content(request: Request, iid: str, data: schema.Reason, service=Depends(svc)):
    return ok(request, sensitive_review(service, iid, lambda: service.content(iid, data.reason)))


@router.post(
    "/interviews/{iid}/retry-report", response_model=Envelope, dependencies=[Depends(access("report:retry"))]
)
def retry_report(
    request: Request, iid: str, data: schema.Reason, idempotency_key: str = Header(...), service=Depends(svc)
):
    return ok(
        request,
        service.idem(
            "report:retry:" + iid,
            idempotency_key,
            data.model_dump(),
            lambda: service.retry_report(iid, data.reason, idempotency_key),
        ),
    )


@router.post(
    "/media/{mid}/playback-grant", response_model=Envelope, dependencies=[Depends(access("media:play"))]
)
def playback(request: Request, mid: str, data: schema.Reason, service=Depends(svc)):
    return ok(request, sensitive_review(service, mid, lambda: service.playback(mid, data.reason)))


@router.get("/quality-tasks", response_model=Envelope, dependencies=[Depends(access("quality:read"))])
def quality(request: Request, p=Depends(paging), service=Depends(svc)):
    conditions = (QualityReview.assignee_id == service.admin.id,) if service.admin.role == "QUALITY" else ()
    return ok(
        request,
        listing(service.db, QualityReview, lambda r: fields(r, QUALITY_FIELDS), **p, conditions=conditions),
    )


@router.get("/quality-assignees", response_model=Envelope, dependencies=[Depends(access("quality:assign"))])
def assignees(request: Request, service=Depends(svc)):
    rows = service.db.scalars(
        select(AdminUser).where(AdminUser.status == "ACTIVE", AdminUser.role.in_(["QUALITY", "SUPER_ADMIN"]))
    ).all()
    return ok(request, {"items": [fields(r, "id display_name role") for r in rows]})


@router.post("/quality-tasks", response_model=Envelope, dependencies=[Depends(access("quality:assign"))])
def quality_create(
    request: Request, data: schema.QualityInput, idempotency_key: str = Header(...), service=Depends(svc)
):
    return ok(
        request,
        service.idem(
            "quality:create", idempotency_key, data.model_dump(), lambda: service.quality_create(data)
        ),
    )


@router.patch(
    "/quality-tasks/{qid}", response_model=Envelope, dependencies=[Depends(access("quality:update"))]
)
def quality_update(
    request: Request,
    qid: str,
    data: schema.QualityUpdate,
    idempotency_key: str = Header(...),
    service=Depends(svc),
):
    return ok(
        request,
        service.idem(
            "quality:update:" + qid,
            idempotency_key,
            data.model_dump(),
            lambda: service.quality_update(qid, data),
        ),
    )


@router.get("/finance/summary", response_model=Envelope, dependencies=[Depends(access("finance:read"))])
def finance(request: Request, m=Depends(metrics)):
    return ok(request, m.finance())


@router.get("/orders", response_model=Envelope, dependencies=[Depends(access("finance:read"))])
def orders(
    request: Request,
    q: str = Query("", max_length=120),
    status: str = "",
    p=Depends(paging),
    service=Depends(svc),
):
    conditions = []
    if q:
        number = numeric_uid(q)
        conditions.append(
            or_(
                Order.id.contains(q, autoescape=True),
                Order.user_id.in_(select(User.id).where(User.uid == number)) if number is not None else False,
            )
        )
    if status:
        conditions.append(Order.status == status)
    return ok(
        request,
        with_user_uids(
            service.db,
            listing(
                service.db,
                Order,
                lambda r: {
                    **fields(r, ORDER_FIELDS),
                    "interview_credits": BillingService(service.rt, service.db, r.user_id).order_credits(r),
                },
                **p,
                conditions=conditions,
            ),
        ),
    )


@router.get("/refunds", response_model=Envelope, dependencies=[Depends(access("finance:read"))])
def refunds(request: Request, p=Depends(paging), service=Depends(svc)):
    return ok(
        request,
        listing(
            service.db,
            RefundRequest,
            lambda r: fields(r, "id order_id amount_minor reason status created_at"),
            **p,
        ),
    )


@router.post("/refunds", response_model=Envelope, dependencies=[Depends(access("order:refund"))])
def refund(
    request: Request, data: schema.RefundInput, idempotency_key: str = Header(...), service=Depends(svc)
):
    return ok(
        request,
        service.idem("refund:direct", idempotency_key, data.model_dump(), lambda: service.refund(data)),
    )


@router.get("/products", response_model=Envelope, dependencies=[Depends(access("product:read"))])
def products(request: Request, p=Depends(paging), service=Depends(svc)):
    return ok(request, listing(service.db, Product, lambda r: fields(r, PRODUCT_FIELDS), **p))


@router.post("/products", response_model=Envelope, dependencies=[Depends(access("product:write"))])
def product(
    request: Request, data: schema.ProductInput, idempotency_key: str = Header(...), service=Depends(svc)
):
    return ok(
        request,
        service.idem("product:create", idempotency_key, data.model_dump(), lambda: service.product(data)),
    )


@router.put("/products/{pid}", response_model=Envelope, dependencies=[Depends(access("product:write"))])
def update_product(
    request: Request,
    pid: str,
    data: schema.ProductUpdate,
    idempotency_key: str = Header(...),
    service=Depends(svc),
):
    return ok(
        request,
        service.idem(
            "product:update:" + pid,
            idempotency_key,
            data.model_dump(),
            lambda: service.update_product(pid, data),
        ),
    )


@router.post(
    "/products/{pid}/publish", response_model=Envelope, dependencies=[Depends(access("product:write"))]
)
def publish(
    request: Request, pid: str, data: schema.Reason, idempotency_key: str = Header(...), service=Depends(svc)
):
    return ok(
        request,
        service.idem(
            "product:publish:direct:" + pid,
            idempotency_key,
            data.model_dump(),
            lambda: service.publish(pid, data.reason),
        ),
    )


@router.post(
    "/products/{pid}/offline", response_model=Envelope, dependencies=[Depends(access("product:write"))]
)
def offline_product(
    request: Request, pid: str, data: schema.Reason, idempotency_key: str = Header(...), service=Depends(svc)
):
    return ok(
        request,
        service.idem(
            "product:offline:" + pid,
            idempotency_key,
            data.model_dump(),
            lambda: service.offline(pid, data.reason),
        ),
    )


@router.get("/payment-channels", response_model=Envelope, dependencies=[Depends(access("payment:read"))])
def payments(request: Request, service=Depends(svc)):
    return ok(request, service.payments())


@router.put(
    "/payment-channels/{channel}", response_model=Envelope, dependencies=[Depends(access("payment:write"))]
)
def payment(
    request: Request,
    channel: str,
    data: schema.PaymentInput,
    idempotency_key: str = Header(...),
    service=Depends(svc),
):
    return ok(
        request,
        service.idem(
            "payment:direct:" + channel,
            idempotency_key,
            data.model_dump(),
            lambda: service.payment(channel, data),
        ),
    )


@router.post(
    "/payment-channels/{channel}/validate",
    response_model=Envelope,
    dependencies=[Depends(access("payment:write"))],
)
def validate_payment(request: Request, channel: str, service=Depends(svc)):
    from app.modules.billing.wechat_pay import WeChatPayments

    require(channel in ("WECHAT", "ALIPAY"), "INVALID_CHANNEL", "渠道不存在", 404)
    configured = any(p["channel"] == channel for p in service.payments()["items"])
    service.audit("PAYMENT_VALIDATED", channel)
    return ok(
        request,
        {
            "configured": configured,
            **(WeChatPayments(service.rt, service.db).readiness() if channel == "WECHAT" else {"adapter_ready": False}),
            "message": "已检查本机密钥、回调及绑定声明；不会发起扣款，不代表微信已确认绑定"
                if channel == "WECHAT" else "支付宝适配器尚未配置",
        },
    )


@router.get("/reconciliations", response_model=Envelope, dependencies=[Depends(access("finance:read"))])
def reconciliations(request: Request, p=Depends(paging), service=Depends(svc)):
    return ok(
        request,
        listing(
            service.db,
            Reconciliation,
            lambda r: fields(r, "id channel bill_date status total_rows difference_count created_at"),
            **p,
        ),
    )


@router.get(
    "/reconciliations/{bid}/items", response_model=Envelope, dependencies=[Depends(access("finance:read"))]
)
def reconciliation_items(request: Request, bid: str, p=Depends(paging), service=Depends(svc)):
    return ok(
        request,
        listing(
            service.db,
            ReconciliationItem,
            lambda r: fields(r, "id order_id difference_type amount_minor status resolution created_at"),
            **p,
            conditions=(ReconciliationItem.batch_id == bid,),
        ),
    )


@router.post(
    "/reconciliations/run", response_model=Envelope, dependencies=[Depends(access("reconciliation:write"))]
)
def reconcile(
    request: Request,
    data: schema.ReconciliationInput,
    idempotency_key: str = Header(...),
    service=Depends(svc),
):
    return ok(
        request,
        service.idem(
            "reconciliation:run", idempotency_key, data.model_dump(), lambda: service.reconciliation(data)
        ),
    )


@router.patch(
    "/reconciliation-items/{rid}",
    response_model=Envelope,
    dependencies=[Depends(access("reconciliation:write"))],
)
def resolve(
    request: Request, rid: str, data: schema.Reason, idempotency_key: str = Header(...), service=Depends(svc)
):
    def operation():
        row = service.get(ReconciliationItem, rid)
        row.status, row.resolution = "RESOLVED", data.reason
        service.audit("RECONCILIATION_RESOLVED", rid, data.reason)
        return {"id": rid, "status": row.status}

    return ok(
        request, service.idem("reconciliation:resolve:" + rid, idempotency_key, data.model_dump(), operation)
    )


@router.get("/ai/costs", response_model=Envelope, dependencies=[Depends(access("ai:read"))])
def ai(request: Request, m=Depends(metrics)):
    return ok(request, m.ai(request.app.state.runtime.settings))


@router.get("/admin-users", response_model=Envelope, dependencies=[Depends(access("system:read"))])
def admins(request: Request, p=Depends(paging), service=Depends(svc)):
    return ok(request, listing(service.db, AdminUser, AdminAuth.view, **p))


@router.post("/admin-users", response_model=Envelope, dependencies=[Depends(access("admin:write"))])
def create(
    request: Request, data: schema.AdminCreate, idempotency_key: str = Header(...), service=Depends(svc)
):
    return ok(
        request,
        service.idem("admin:create", idempotency_key, data.model_dump(), lambda: service.admin_create(data)),
    )


@router.patch("/admin-users/{aid}", response_model=Envelope, dependencies=[Depends(access("admin:write"))])
def change(
    request: Request,
    aid: str,
    data: schema.AdminUpdate,
    idempotency_key: str = Header(...),
    service=Depends(svc),
):
    return ok(
        request,
        service.idem(
            "admin:update:" + aid, idempotency_key, data.model_dump(), lambda: service.admin_update(aid, data)
        ),
    )


@router.get("/roles", response_model=Envelope, dependencies=[Depends(access("system:read"))])
def roles(request: Request):
    return ok(
        request,
        {
            "items": [
                {"role": r, "label": ROLE_LABELS[r], "permissions": sorted(p)} for r, p in PERMISSIONS.items()
            ]
        },
    )


@router.get("/audit-logs", response_model=Envelope, dependencies=[Depends(access("audit:read"))])
def audits(request: Request, q: str = Query("", max_length=120), p=Depends(paging), service=Depends(svc)):
    number = numeric_uid(q)
    conditions = (
        (
            or_(
                AdminAudit.action.contains(q, autoescape=True),
                AdminAudit.resource_id.in_(select(cast(User.id, String)).where(User.uid == number))
                if number is not None
                else False,
            ),
        )
        if q
        else ()
    )
    return ok(
        request,
        with_resource_uids(
            service.db,
            listing(
                service.db,
                AdminAudit,
                lambda r: fields(r, "id admin_id action resource_id reason result ip request_id created_at"),
                **p,
                conditions=conditions,
            ),
        ),
    )
