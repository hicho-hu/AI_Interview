from fastapi import APIRouter, Depends, Header, Query, Request

from app.api.admin import access, svc
from app.api.dependencies import current_user, db_session, ok
from app.db import sms_repository as repo
from app.modules.accounts.phone import PhoneAccountService
from app.modules.messaging.management import SMSManagementService
from app.schemas import sms as schema
from app.schemas.admin import Reason
from app.schemas.contracts import Envelope

router = APIRouter(tags=["手机号账号与短信验证码"])
admin_router = APIRouter(prefix="/admin/sms", tags=["短信模板管理"])


def ip(request):
    return request.client.host if request.client else "local"


@router.get("/auth/methods", response_model=Envelope)
def methods(request: Request, db=Depends(db_session, scope="function")):
    return ok(request, SMSManagementService(request.app.state.runtime, db).methods())


@router.post("/auth/sms-code", response_model=Envelope)
def send_public(data: schema.PublicSMSCode, request: Request, idempotency_key: str = Header(...)):
    return ok(request, PhoneAccountService(request.app.state.runtime).send_code(data, idempotency_key, ip(request)))


@router.post("/users/me/sms-code", response_model=Envelope)
def send_owner(data: schema.OwnerSMSCode, request: Request, idempotency_key: str = Header(...), user=Depends(current_user)):
    return ok(request, PhoneAccountService(request.app.state.runtime, user.id).send_code(data, idempotency_key, ip(request)))


@router.post("/auth/phone-register", response_model=Envelope, status_code=201)
def register(data: schema.PhoneRegister, request: Request, idempotency_key: str = Header(...)):
    return ok(request, PhoneAccountService(request.app.state.runtime).consume(data, "REGISTER", idempotency_key))


@router.post("/auth/phone-login", response_model=Envelope)
def login(data: schema.PhoneLogin, request: Request, idempotency_key: str = Header(...)):
    return ok(request, PhoneAccountService(request.app.state.runtime).consume(data, "LOGIN", idempotency_key))


@router.post("/auth/phone-password-login", response_model=Envelope)
def password_login(data: schema.PhonePasswordLogin, request: Request):
    return ok(request, PhoneAccountService(request.app.state.runtime).password_login(data, ip(request)))


@router.post("/auth/phone-password-reset", response_model=Envelope)
def reset_password(data: schema.PhonePasswordReset, request: Request, idempotency_key: str = Header(...)):
    return ok(request, PhoneAccountService(request.app.state.runtime).consume(data, "RESET_PASSWORD", idempotency_key))


@router.post("/users/me/phone-binding", response_model=Envelope)
def bind_phone(data: schema.PhoneBinding, request: Request, idempotency_key: str = Header(...), authorization: str = Header("")):
    return ok(request, PhoneAccountService(request.app.state.runtime).authenticated_consume(data, "BIND_PHONE", idempotency_key, authorization))


@router.post("/users/me/phone-change", response_model=Envelope)
def change_phone(data: schema.PhoneChange, request: Request, idempotency_key: str = Header(...), authorization: str = Header("")):
    return ok(request, PhoneAccountService(request.app.state.runtime).authenticated_consume(data, "CHANGE_PHONE", idempotency_key, authorization))


def manager(service):
    return SMSManagementService(service.rt, service.db, service.admin, service.request)


@admin_router.get("/status", response_model=Envelope, dependencies=[Depends(access("sms:read"))])
def status(request: Request, service=Depends(svc)):
    return ok(request, manager(service).view())


@admin_router.post("/sync", response_model=Envelope, dependencies=[Depends(access("sms:write"))])
def sync(data: Reason, request: Request, idempotency_key: str = Header(...), service=Depends(svc)):
    return ok(request, service.idem("sms:sync", idempotency_key, data.model_dump(), lambda: manager(service).sync(data.reason)))


@admin_router.put("/channel", response_model=Envelope, dependencies=[Depends(access("sms:write"))])
def channel(data: schema.SMSChannelInput, request: Request, idempotency_key: str = Header(...), service=Depends(svc)):
    return ok(request, service.idem("sms:channel", idempotency_key, data.model_dump(), lambda: manager(service).enable(data.enabled, data.reason)))


@admin_router.put("/templates/{purpose}", response_model=Envelope, dependencies=[Depends(access("sms:write"))])
def configure(purpose: schema.Purpose, data: schema.SMSTemplateInput, request: Request, idempotency_key: str = Header(...), service=Depends(svc)):
    return ok(request, service.idem("sms:config:" + purpose, idempotency_key, data.model_dump(), lambda: manager(service).configure(purpose, data)))


@admin_router.get("/templates/history", response_model=Envelope, dependencies=[Depends(access("sms:read"))])
def history(request: Request, service=Depends(svc)):
    return ok(request, {"items": [manager(service).config_view(row) for row in repo.configurations(service.db, history=True)]})


@admin_router.get("/records", response_model=Envelope, dependencies=[Depends(access("sms:read"))])
def records(request: Request, page: int = Query(1, ge=1), page_size: int = Query(20, ge=1, le=100), service=Depends(svc)):
    return ok(request, manager(service).records(page, page_size))


@admin_router.get("/audit-logs", response_model=Envelope, dependencies=[Depends(access("sms:read"))])
def audit_logs(request: Request, page: int = Query(1, ge=1), page_size: int = Query(20, ge=1, le=100), service=Depends(svc)):
    rows, total = repo.audits(service.db, page, page_size)
    return ok(request, {"items": [{key: getattr(row, key) for key in ("id", "admin_id", "action", "resource_id", "reason", "result", "created_at")} for row in rows], "total": total, "page": page, "page_size": page_size})
