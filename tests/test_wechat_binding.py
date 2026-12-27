from sqlalchemy import select

from app.db.wechat_models import WeChatIdentity
from tests.conftest import data, login
from tests.test_phone_accounts import PASSWORD, age_sends, register, send
from tests.test_phone_accounts import sms as sms  # noqa: F401
from tests.test_wechat_accounts import begin
from tests.test_wechat_accounts import wechat as wechat  # noqa: F401


def agree(client, headers):
    for kind in ("PRIVACY", "TERMS"):
        data(client.post("/api/v1/users/me/consents", headers=headers,
                         json={"consent_type": kind, "policy_version": "1.0"}))


def bind(client, headers, code="wechat-owner", key="binding"):
    return client.post("/api/v1/users/me/wechat-binding", headers={**headers, "Idempotency-Key": key},
                       json={"code": code})


def test_explicit_binding_is_idempotent_and_quick_login_returns_the_existing_phone_account(client, sms, wechat):
    headers, result, _ = register(client, sms)
    agree(client, headers)
    assert data(client.get("/api/v1/users/me", headers=headers))["wechat_binding"]["bound"] is False
    first = data(bind(client, headers))
    assert first["id"] == result["user"]["id"] and first["wechat_binding"]["bound"] is True
    assert data(bind(client, headers)) == first and len(wechat) == 1
    assert bind(client, headers, "different-code").status_code == 409
    assert len(wechat) == 1
    assert data(bind(client, headers, "wechat-owner:reconfirm", "another-binding-key")) == first
    signed = begin(client, "wechat-owner:login", "quick-after-binding")
    assert signed["user"]["id"] == first["id"] and not signed.get("requires_phone_registration")
    assert "openid" not in str(first).lower() and "secret" not in str(first).lower()


def test_a_wechat_identity_cannot_move_to_another_account(client, sms, wechat):
    first, result, _ = register(client, sms)
    agree(client, first)
    data(bind(client, first))
    age_sends(client)
    other, _, _ = register(client, sms, "13900139000")
    agree(client, other)
    denied = bind(client, other, "wechat-owner:another-code", "other-binding")
    assert denied.status_code == 409 and denied.json()["code"] == "WECHAT_ALREADY_BOUND"
    assert data(client.get("/api/v1/users/me", headers=other))["wechat_binding"]["bound"] is False
    with client.app.state.runtime.db.session() as db:
        owner = db.scalar(select(WeChatIdentity.user_id))
        assert owner == result["user"]["id"]


def test_binding_requires_login_and_verified_phone_before_exchanging_a_code(client, wechat):
    assert bind(client, {}).status_code == 401
    headers, _ = login(client)
    denied = bind(client, headers)
    assert denied.status_code == 409 and denied.json()["code"] == "PHONE_NOT_BOUND"
    assert not wechat


def test_sms_registration_can_skip_password_but_still_requires_a_phone_proof(client, sms):
    proof = send(client, sms, "13800138000", "REGISTER", "no-password-code")
    body = {**proof, "agreed": True}
    response = client.post("/api/v1/auth/phone-register", headers={"Idempotency-Key": "no-password"}, json=body)
    result = data(response, 201)
    assert result["user"]["phone_verified"] and not result["user"]["has_phone_password"]
    assert data(client.post("/api/v1/auth/phone-register", headers={"Idempotency-Key": "no-password"}, json=body)) == result
    denied = client.post("/api/v1/auth/phone-password-login", json={"phone": body["phone"], "password": PASSWORD, "agreed": True})
    assert denied.status_code == 401
