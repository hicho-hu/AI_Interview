from fastapi import APIRouter, Depends, Query, Request
from sqlalchemy import func, select

from app.api.dependencies import admin_user, db_session, ok
from app.db.admin_repository import with_user_uids
from app.db.models import AICallLog, AuditLog, Interview, User
from app.db.repository import page_query
from app.schemas.contracts import Envelope

router = APIRouter(tags=["运营与反馈"])


@router.get("/admin/stats", response_model=Envelope)
def stats(request: Request, db=Depends(db_session, scope="function"), user=Depends(admin_user)):
    counts = dict(db.execute(select(Interview.status, func.count()).group_by(Interview.status)).all())
    return ok(
        request,
        {
            "users": db.scalar(select(func.count()).select_from(User)),
            "interviews": counts,
            "ai_calls": db.scalar(select(func.count()).select_from(AICallLog)),
            "ai_cost_microunits": db.scalar(select(func.coalesce(func.sum(AICallLog.cost_microunits), 0))),
        },
    )


@router.get("/admin/ai-calls", response_model=Envelope)
def ai_calls(
    request: Request,
    page: int = Query(1, ge=1),
    page_size: int = Query(20, ge=1, le=100),
    db=Depends(db_session, scope="function"),
    user=Depends(admin_user),
):
    rows, total = page_query(db, select(AICallLog).order_by(AICallLog.created_at.desc()), page, page_size)
    return ok(
        request,
        with_user_uids(
            db,
            {
                "items": [
                    {
                        k: getattr(r, k)
                        for k in (
                            "id",
                            "user_id",
                            "interview_id",
                            "turn_id",
                            "provider",
                            "model",
                            "call_type",
                            "input_tokens",
                            "output_tokens",
                            "latency_ms",
                            "cost_microunits",
                            "units",
                            "status",
                            "request_id",
                        )
                    }
                    for r in rows
                ],
                "total": total,
            },
        ),
    )


@router.get("/admin/business-audit-logs", response_model=Envelope)
def audits(
    request: Request,
    page: int = Query(1, ge=1),
    page_size: int = Query(20, ge=1, le=100),
    db=Depends(db_session, scope="function"),
    user=Depends(admin_user),
):
    rows, total = page_query(db, select(AuditLog).order_by(AuditLog.created_at.desc()), page, page_size)
    return ok(
        request,
        with_user_uids(
            db,
            {
                "items": [
                    {
                        k: getattr(r, k)
                        for k in ("id", "user_id", "action", "resource_id", "request_id", "created_at")
                    }
                    for r in rows
                ],
                "total": total,
            },
        ),
    )
