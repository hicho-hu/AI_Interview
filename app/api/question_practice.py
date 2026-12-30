from fastapi import APIRouter, Depends, Header, Query, Request, Response, WebSocket

from app.api.dependencies import current_user, db_session, ok, service
from app.db import question_practice_repository as repo
from app.modules.question_practice.explanation import PracticeExplanationService
from app.modules.question_practice.service import QuestionPracticeService
from app.modules.question_practice.speech import PracticeSpeechService
from app.schemas.contracts import Envelope
from app.schemas.question_practice import PracticeAnswer, PracticeStart, PracticeTranscription

router = APIRouter(prefix="/question-practice", tags=["大厂真题实操"])


@router.websocket("/sessions/{sid}/live-transcription")
async def live_transcription(websocket: WebSocket, sid: str):
    from app.modules.interview.transcription import transcribe_socket
    from app.modules.question_practice.transcription import PracticeCaptionScope

    await transcribe_socket(websocket, None, practice_scope=PracticeCaptionScope(websocket.app.state.runtime, sid))


@router.get("/companies", response_model=Envelope)
def companies(
    request: Request,
    position_code: str = "",
    db=Depends(db_session, scope="function"),
    user=Depends(current_user),
):
    return ok(request, service(QuestionPracticeService, request, db, user).companies(position_code))


@router.get("/entitlements", response_model=Envelope)
def entitlements(request: Request, db=Depends(db_session, scope="function"), user=Depends(current_user)):
    return ok(request, service(QuestionPracticeService, request, db, user).entitlements().view())


@router.get("/companies/{company_id}/questions", response_model=Envelope)
def questions(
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


@router.post("/sessions", response_model=Envelope, status_code=201)
def start(
    data: PracticeStart,
    request: Request,
    idempotency_key: str = Header(...),
    db=Depends(db_session, scope="function"),
    user=Depends(current_user),
):
    return ok(request, service(QuestionPracticeService, request, db, user).start(data, idempotency_key))


@router.get("/sessions", response_model=Envelope)
def history(
    request: Request,
    page: int = Query(1, ge=1),
    page_size: int = Query(20, ge=1, le=100),
    db=Depends(db_session, scope="function"),
    user=Depends(current_user),
):
    rows, total = repo.history(db, user.id, page, page_size)
    svc = service(QuestionPracticeService, request, db, user)
    return ok(
        request,
        {"items": [svc.view(row) for row in rows], "total": total, "page": page, "page_size": page_size},
    )


@router.get("/sessions/{sid}", response_model=Envelope)
def detail(sid: str, request: Request, db=Depends(db_session, scope="function"), user=Depends(current_user)):
    return ok(
        request,
        service(QuestionPracticeService, request, db, user).view(repo.owned_session(db, sid, user.id)),
    )


@router.post("/sessions/{sid}/answers", response_model=Envelope)
def answer(
    sid: str,
    data: PracticeAnswer,
    request: Request,
    idempotency_key: str = Header(...),
    db=Depends(db_session, scope="function"),
    user=Depends(current_user),
):
    return ok(request, service(QuestionPracticeService, request, db, user).answer(sid, data, idempotency_key))


@router.post("/sessions/{sid}/transcriptions", response_model=Envelope)
def transcribe(
    sid: str,
    data: PracticeTranscription,
    request: Request,
    idempotency_key: str = Header(...),
    db=Depends(db_session, scope="function"),
    user=Depends(current_user),
):
    return ok(
        request, service(QuestionPracticeService, request, db, user).transcribe(sid, data, idempotency_key)
    )


@router.post("/sessions/{sid}/rounds/{round_no}/audio", response_model=Envelope)
def question_audio(sid: str, round_no: int, request: Request,
                   db=Depends(db_session, scope="function"), user=Depends(current_user)):
    return ok(request, service(PracticeSpeechService, request, db, user).ensure(sid, round_no))


@router.get("/sessions/{sid}/rounds/{round_no}/audio/content")
def question_audio_content(sid: str, round_no: int, request: Request,
                           db=Depends(db_session, scope="function"), user=Depends(current_user)):
    audio, mime = service(PracticeSpeechService, request, db, user).content(sid, round_no)
    return Response(audio, media_type=mime,
                    headers={"Cache-Control": "private, no-store", "X-Content-Type-Options": "nosniff"})


@router.post("/sessions/{sid}/closing-audio", response_model=Envelope)
def closing_audio(sid: str, request: Request, db=Depends(db_session, scope="function"), user=Depends(current_user)):
    return ok(request, service(PracticeSpeechService, request, db, user).ensure_closing(sid))


@router.get("/sessions/{sid}/closing-audio/content")
def closing_audio_content(sid: str, request: Request, db=Depends(db_session, scope="function"), user=Depends(current_user)):
    audio, mime = service(PracticeSpeechService, request, db, user).closing_content(sid)
    return Response(audio, media_type=mime,
                    headers={"Cache-Control": "private, no-store", "X-Content-Type-Options": "nosniff"})


@router.get("/sessions/{sid}/explanation", response_model=Envelope)
def explanation(sid: str, request: Request, db=Depends(db_session, scope="function"), user=Depends(current_user)):
    return ok(request, service(PracticeExplanationService, request, db, user).get(sid))


@router.post("/sessions/{sid}/explanation", response_model=Envelope)
def create_explanation(sid: str, request: Request, idempotency_key: str = Header(...),
                       db=Depends(db_session, scope="function"), user=Depends(current_user)):
    return ok(request, service(PracticeExplanationService, request, db, user).start(sid, idempotency_key))


@router.post("/sessions/{sid}/finish", response_model=Envelope)
def finish(
    sid: str,
    request: Request,
    idempotency_key: str = Header(...),
    db=Depends(db_session, scope="function"),
    user=Depends(current_user),
):
    return ok(request, service(QuestionPracticeService, request, db, user).finish(sid, idempotency_key))


@router.post("/sessions/{sid}/report/retry", response_model=Envelope)
def retry_report(sid: str, request: Request, idempotency_key: str = Header(...),
                 db=Depends(db_session, scope="function"), user=Depends(current_user)):
    return ok(request, service(QuestionPracticeService, request, db, user).retry_report(sid, idempotency_key))


@router.post("/sessions/{sid}/report/regenerate", response_model=Envelope)
def regenerate_report(sid: str, request: Request, idempotency_key: str = Header(...),
                      db=Depends(db_session, scope="function"), user=Depends(current_user)):
    return ok(request, service(QuestionPracticeService, request, db, user).regenerate_report(sid, idempotency_key))
