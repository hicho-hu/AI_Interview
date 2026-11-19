from typing import Optional

from fastapi import APIRouter, Depends, Header, Query, Request

from app.api.dependencies import current_user, db_session, ok, service
from app.modules.experience.service import ExperienceService
from app.schemas.contracts import Envelope
from app.schemas.experience import ExperienceInput

router = APIRouter(prefix="/experience-feedback", tags=["面试体验评价"])


@router.get("", response_model=Envelope)
def get(request: Request, interview_id: Optional[str] = None, practice_session_id: Optional[str] = None,
        page: int = Query(1, ge=1), page_size: int = Query(20, ge=1, le=100),
        db=Depends(db_session, scope="function"), user=Depends(current_user)):
    svc = service(ExperienceService, request, db, user)
    return ok(request, svc.get(interview_id, practice_session_id) if interview_id or practice_session_id else svc.listing(page, page_size))


@router.post("", response_model=Envelope)
def submit(data: ExperienceInput, request: Request, idempotency_key: str = Header(...),
           db=Depends(db_session, scope="function"), user=Depends(current_user)):
    return ok(request, service(ExperienceService, request, db, user).submit(data, idempotency_key))
