from typing import Literal, Optional

from fastapi import APIRouter, Depends, Header, Query, Request

from app.api.admin import access, svc
from app.api.dependencies import current_user, db_session, ok, service
from app.modules.feedback.service import FeedbackManagement, FeedbackService
from app.schemas.contracts import Envelope, FeedbackCategory, FeedbackInput, FeedbackReply

router = APIRouter(tags=["用户问题反馈"])
admin_router = APIRouter(prefix="/admin/feedback", tags=["问题反馈管理"])


def optional_user(request: Request, authorization: str = Header(""), db=Depends(db_session, scope="function")):
    return current_user(request, db, authorization) if authorization else None


@router.post("/feedback", response_model=Envelope, status_code=201)
def submit(data: FeedbackInput, request: Request, idempotency_key: Optional[str] = Header(None),
           db=Depends(db_session, scope="function"), user=Depends(optional_user)):
    manager = FeedbackService(request.app.state.runtime, db, user.id if user else None, request.state.request_id)
    return ok(request, manager.submit(data, idempotency_key, request.client.host if request.client else "unknown"))


@router.get("/feedback", response_model=Envelope)
def mine(request: Request, page: int = Query(1, ge=1), page_size: int = Query(20, ge=1, le=100),
         db=Depends(db_session, scope="function"), user=Depends(current_user)):
    return ok(request, service(FeedbackService, request, db, user).mine(page, page_size))


@admin_router.get("", response_model=Envelope, dependencies=[Depends(access("feedback:read"))])
def listing(request: Request, page: int = Query(1, ge=1), page_size: int = Query(20, ge=1, le=100),
            q: str = Query("", max_length=120), status: Optional[Literal["OPEN", "RESOLVED", "REJECTED"]] = None,
            category: Optional[FeedbackCategory] = None, admin=Depends(svc)):
    return ok(request, FeedbackManagement(admin).listing(page, page_size, q.strip(), status, category))


@admin_router.get("/{feedback_id}", response_model=Envelope, dependencies=[Depends(access("feedback:read"))])
def detail(feedback_id: str, request: Request, admin=Depends(svc)):
    return ok(request, FeedbackManagement(admin).detail(feedback_id))


@admin_router.patch("/{feedback_id}", response_model=Envelope, dependencies=[Depends(access("feedback:write"))])
def update(feedback_id: str, data: FeedbackReply, request: Request,
           idempotency_key: Optional[str] = Header(None), admin=Depends(svc)):
    def operation():
        return FeedbackManagement(admin).update(feedback_id, data)

    result = admin.idem("feedback:update:" + feedback_id, idempotency_key, data.model_dump(), operation) if idempotency_key is not None else operation()
    return ok(request, result)
