from fastapi import APIRouter, Depends, Header, Query, Request, Response

from app.api.dependencies import admin_user, current_user, db_session, ok, service
from app.db import share_challenge_repository as challenges
from app.db import share_repository as repo
from app.modules.sharing.challenge import ShareChallengeService
from app.modules.sharing.service import ShareService
from app.schemas.contracts import Envelope
from app.schemas.question_practice import PracticeAnswer
from app.schemas.sharing import ShareClaim, ShareCreate, ShareReply, ShareVisit

router = APIRouter(tags=["小程序分享与挑战"])


@router.post("/shares", response_model=Envelope)
def create(
    data: ShareCreate,
    request: Request,
    idempotency_key: str = Header(...),
    db=Depends(db_session, scope="function"),
    user=Depends(current_user),
):
    return ok(request, service(ShareService, request, db, user).create(data, idempotency_key))


@router.get("/shares/growth", response_model=Envelope)
def growth(request: Request, db=Depends(db_session, scope="function"), user=Depends(current_user)):
    return ok(request, repo.growth(db, user.id))


@router.get("/shares/{token}", response_model=Envelope)
def detail(token: str, request: Request, db=Depends(db_session, scope="function")):
    return ok(request, ShareService(request.app.state.runtime, db).public(token))


@router.post("/shares/{token}/visits", response_model=Envelope)
def visit(token: str, data: ShareVisit, request: Request, db=Depends(db_session, scope="function")):
    return ok(request, ShareService(request.app.state.runtime, db).visit(token, data.visitor_id))


@router.post("/shares/{token}/claim", response_model=Envelope)
def claim(
    token: str,
    data: ShareClaim,
    request: Request,
    db=Depends(db_session, scope="function"),
    user=Depends(current_user),
):
    return ok(request, service(ShareService, request, db, user).claim(token, data))


@router.post("/shares/{token}/revoke", response_model=Envelope)
def revoke(
    token: str, request: Request, db=Depends(db_session, scope="function"), user=Depends(current_user)
):
    return ok(request, service(ShareService, request, db, user).revoke(token))


@router.post("/shares/{token}/replies", response_model=Envelope)
def reply(token: str, data: ShareReply, request: Request, db=Depends(db_session, scope="function")):
    return ok(request, ShareService(request.app.state.runtime, db).reply(token, data))


@router.get("/shares/{token}/manage", response_model=Envelope)
def manage(
    token: str, request: Request, db=Depends(db_session, scope="function"), user=Depends(current_user)
):
    return ok(request, service(ShareService, request, db, user).manage(token))


@router.get("/shares/{token}/code")
def code(token: str, request: Request, db=Depends(db_session, scope="function"), user=Depends(current_user)):
    from app.providers.wechat_share import mini_code

    repo.owned_link(db, token, user.id)
    return Response(
        mini_code(request.app.state.runtime, token),
        media_type="image/png",
        headers={"Cache-Control": "private, no-store"},
    )


@router.post("/shares/{token}/challenges", response_model=Envelope, status_code=201)
def start_challenge(
    token: str,
    request: Request,
    idempotency_key: str = Header(...),
    db=Depends(db_session, scope="function"),
    user=Depends(current_user),
):
    return ok(request, service(ShareChallengeService, request, db, user).start_share(token, idempotency_key))


@router.get("/share-challenges/{sid}", response_model=Envelope)
def challenge(
    sid: str, request: Request, db=Depends(db_session, scope="function"), user=Depends(current_user)
):
    return ok(
        request,
        service(ShareChallengeService, request, db, user).view(challenges.owned_session(db, sid, user.id)),
    )


@router.post("/share-challenges/{sid}/answers", response_model=Envelope)
def answer(
    sid: str,
    data: PracticeAnswer,
    request: Request,
    idempotency_key: str = Header(...),
    db=Depends(db_session, scope="function"),
    user=Depends(current_user),
):
    return ok(request, service(ShareChallengeService, request, db, user).answer(sid, data, idempotency_key))


@router.post("/share-challenges/{sid}/finish", response_model=Envelope)
def finish(
    sid: str,
    request: Request,
    idempotency_key: str = Header(...),
    db=Depends(db_session, scope="function"),
    user=Depends(current_user),
):
    return ok(request, service(ShareChallengeService, request, db, user).finish(sid, idempotency_key))


@router.get("/admin/shares/analytics", response_model=Envelope)
def analytics(
    request: Request,
    page: int = Query(1, ge=1),
    page_size: int = Query(20, ge=1, le=100),
    db=Depends(db_session, scope="function"),
    admin=Depends(admin_user),
):
    return ok(request, {"scenes": repo.stats(db), **repo.admin_links(db, page, page_size)})
