from fastapi import APIRouter, Depends, Request

from app.api.dependencies import current_user, db_session, ok, service
from app.modules.accounts.service import AccountService
from app.schemas import accounts as schema
from app.schemas.contracts import Envelope

router = APIRouter(tags=["账号资料"])


@router.patch("/users/me/avatar", response_model=Envelope)
def avatar(
    data: schema.AvatarInput,
    request: Request,
    db=Depends(db_session, scope="function"),
    user=Depends(current_user),
):
    return ok(
        request,
        service(AccountService, request, db, user).avatar(data.asset_id, data.system_avatar_key),
    )


@router.patch("/users/me/contact", response_model=Envelope)
def contact(
    data: schema.ContactInput,
    request: Request,
    db=Depends(db_session, scope="function"),
    user=Depends(current_user),
):
    return ok(request, service(AccountService, request, db, user).contact(data.phone.strip()))
