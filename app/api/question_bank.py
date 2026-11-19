"""Public directory endpoints reserved for the future question-bank experience."""

from fastapi import APIRouter, Depends, Query, Request

from app.api.dependencies import current_user, db_session, ok, service
from app.db import question_bank_repository as repo
from app.modules.question_practice.service import QuestionPracticeService
from app.schemas.contracts import Envelope

router = APIRouter(prefix="/question-bank", tags=["公司与岗位题库"])


@router.get("/companies", response_model=Envelope)
def companies(request: Request, db=Depends(db_session, scope="function")):
    return ok(request, repo.companies(db, public=True))


@router.get("/positions", response_model=Envelope)
def positions(request: Request, db=Depends(db_session, scope="function")):
    return ok(request, repo.positions(db, public=True))


@router.get("/companies/{company_id}/questions", response_model=Envelope)
def company_questions(
    company_id: str,
    request: Request,
    position_code: str = "",
    page: int = Query(1, ge=1),
    page_size: int = Query(20, ge=1, le=100),
    db=Depends(db_session, scope="function"),
    user=Depends(current_user),
):
    return ok(
        request,
        service(QuestionPracticeService, request, db, user).questions(
            company_id, position_code, page, page_size
        ),
    )
