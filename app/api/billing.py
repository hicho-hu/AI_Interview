from typing import Literal

from fastapi import APIRouter, Depends, Header, Query, Request, Response
from fastapi.concurrency import run_in_threadpool
from fastapi.responses import JSONResponse
from sqlalchemy import func, select

from app.api.dependencies import current_user, db_session, ok, service
from app.core.errors import BusinessError, require
from app.db import product_repository
from app.db.models import AICallLog, Order, Usage
from app.db.product_repository import configured, published
from app.db.repository import owned, page_query
from app.modules.billing.catalog import default_catalog
from app.modules.billing.eligibility import eligibility
from app.modules.billing.payment_policy import development_payment
from app.modules.billing.service import BillingService
from app.modules.billing.wechat_pay import WeChatPayments, receive_notification
from app.schemas.contracts import Envelope, OrderInput
from app.schemas.payments import WeChatPaymentInput

router = APIRouter(prefix="/billing", tags=["权益与订单"])


def catalog(db, user=None):
    rows = published(db)
    items = {}
    for r in rows:
        # The first row for each code has the greatest published version.
        if r.code in items:
            continue
        items[r.code] = {
            "code": r.code,
            "kind": r.kind,
            "name": r.name,
            "amount_minor": r.amount_minor,
            "credits": r.credits,
            "interview_credits": r.interview_credits,
            "currency": r.currency,
            "version": r.version,
            "vip_days": r.vip_days,
            "validity_days": r.validity_days,
            "original_minor": r.original_minor,
            "description": r.description,
            "new_user_only": r.new_user_only,
            "new_user_window_days": r.new_user_window_days,
        }
    result = list(items.values()) if items or configured(db) else default_catalog()
    if user is not None:
        paid = product_repository.has_paid(db, user.id)
        for item in result:
            item.update(eligibility(user, item, paid))
    return result


@router.get("/products", response_model=Envelope)
def products(request: Request, db=Depends(db_session, scope="function"), user=Depends(current_user)):
    methods = service(WeChatPayments, request, db, user).readiness()["methods"]
    mock = request.app.state.runtime.settings.mock_payment_enabled and not methods
    return ok(
        request,
        {
            "items": catalog(db, user),
            "payment_enabled": bool(methods),
            "wechat_payment_methods": methods,
            "wechat_test_payment": development_payment(request.app.state.runtime.settings),
            "mock_payment_enabled": mock,
            "development_mock_payment": mock,
        },
    )


@router.get("/entitlements", response_model=Envelope)
def entitlements(request: Request, db=Depends(db_session, scope="function"), user=Depends(current_user)):
    return ok(request, service(BillingService, request, db, user).entitlements(user))


@router.get("/usage", response_model=Envelope)
def usage(
    request: Request,
    page: int = Query(1, ge=1),
    page_size: int = Query(20, ge=1, le=100),
    usage_type: list[Literal["INVITER_REWARD", "INVITEE_REWARD"]] = Query(default=[]),
    db=Depends(db_session, scope="function"),
    user=Depends(current_user),
):
    statement = select(Usage).where(Usage.user_id == user.id)
    if usage_type:
        statement = statement.where(Usage.usage_type.in_(usage_type))
    rows, total = page_query(
        db,
        statement.order_by(Usage.created_at.desc()),
        page,
        page_size,
    )
    cost = db.scalar(
        select(func.coalesce(func.sum(AICallLog.cost_microunits), 0)).where(AICallLog.user_id == user.id)
    )
    return ok(
        request,
        {
            "items": [
                {
                    "id": r.id,
                    "interview_id": r.interview_id,
                    "usage_type": r.usage_type,
                    "quantity": r.quantity,
                    "credit_allocations": service(BillingService, request, db, user).allocations(r),
                    "status": r.status,
                    "amount_minor": r.amount_minor,
                    "created_at": str(r.created_at),
                }
                for r in rows
            ],
            "total": total,
            "page": page,
            "page_size": page_size,
            "ai_cost_microunits": cost,
        },
    )


@router.post("/orders", response_model=Envelope, status_code=201)
def create_order(
    data: OrderInput,
    request: Request,
    idempotency_key: str = Header(...),
    db=Depends(db_session, scope="function"),
    user=Depends(current_user),
):
    return ok(request, service(BillingService, request, db, user).order(data, idempotency_key))


@router.get("/orders", response_model=Envelope)
def orders(
    request: Request,
    page: int = Query(1, ge=1),
    page_size: int = Query(20, ge=1, le=100),
    db=Depends(db_session, scope="function"),
    user=Depends(current_user),
):
    rows, total = page_query(
        db, select(Order).where(Order.user_id == user.id).order_by(Order.created_at.desc()), page, page_size
    )
    return ok(
        request,
        {
            "items": [service(BillingService, request, db, user).order_view(r) for r in rows],
            "total": total,
            "page": page,
            "page_size": page_size,
        },
    )


@router.get("/orders/{order_id}", response_model=Envelope)
def order(
    order_id: str, request: Request, db=Depends(db_session, scope="function"), user=Depends(current_user)
):
    return ok(
        request, service(BillingService, request, db, user).order_view(owned(db, Order, order_id, user.id))
    )


@router.post("/orders/{order_id}/dev-pay", response_model=Envelope)
def dev_pay(
    order_id: str,
    request: Request,
    idempotency_key: str = Header(...),
    db=Depends(db_session, scope="function"),
    user=Depends(current_user),
):
    return ok(request, service(BillingService, request, db, user).pay(order_id, idempotency_key))


@router.post("/orders/{order_id}/refund", response_model=Envelope)
def refund(
    order_id: str,
    request: Request,
    idempotency_key: str = Header(...),
    db=Depends(db_session, scope="function"),
    user=Depends(current_user),
):
    return ok(request, service(BillingService, request, db, user).refund(order_id, idempotency_key))


@router.post("/orders/{order_id}/wechat-pay", response_model=Envelope)
def wechat_pay(order_id: str, data: WeChatPaymentInput, request: Request,
               idempotency_key: str = Header(..., min_length=1, max_length=120),
               db=Depends(db_session, scope="function"), user=Depends(current_user)):
    # The immutable per-order payment context supplies idempotency even across new HTTP retry keys.
    return ok(request, service(WeChatPayments, request, db, user).start(order_id, data))


@router.post("/orders/{order_id}/wechat-pay/query", response_model=Envelope)
def wechat_query(order_id: str, request: Request, db=Depends(db_session, scope="function"), user=Depends(current_user)):
    return ok(request, service(WeChatPayments, request, db, user).refresh(order_id))


@router.post("/orders/{order_id}/wechat-pay/close", response_model=Envelope)
def wechat_close(order_id: str, request: Request,
                 idempotency_key: str = Header(..., min_length=1, max_length=120),
                 db=Depends(db_session, scope="function"), user=Depends(current_user)):
    return ok(request, service(WeChatPayments, request, db, user).close(order_id))


@router.post("/wechat/notify", include_in_schema=False)
async def wechat_notify(request: Request):
    try:
        raw = bytearray()
        async for chunk in request.stream():
            raw.extend(chunk)
            require(len(raw) <= 100_000, "WECHAT_PAY_INVALID_NOTIFY", "支付通知过大", 413)
        await run_in_threadpool(receive_notification, request.app.state.runtime, request.headers,
                                bytes(raw), request.state.request_id)
        return Response(status_code=204)
    except BusinessError as exc:
        return JSONResponse({"code": "FAIL", "message": exc.message}, status_code=exc.status)
