"""Retired email entry points stay unreachable; existing account data keeps its owner."""

import pytest
from sqlalchemy import func, select

from app.db.growth_models import EmailChallenge, UserAccount
from app.modules.admin.security import password_hash
from tests.conftest import data, login

RETIRED_PATHS = (
    "/api/v1/auth/email-code", "/api/v1/auth/email-register", "/api/v1/auth/email-login",
    "/api/v1/auth/password-reset", "/api/v1/users/me/email-code", "/api/v1/users/me/email",
    "/api/v1/users/me/password",
)


def legacy_account(client):
    headers, uid = login(client)
    runtime = client.app.state.runtime
    with runtime.db.session() as db:
        db.add(UserAccount(
            user_id=uid, auth_version=0,
            email_hash=runtime.security.identity_hash("email:legacy@example.test"),
            email_encrypted=runtime.security.encrypt("legacy@example.test"),
            password_hash=password_hash("Legacy-secure-password-2026"),
            phone_encrypted=runtime.security.encrypt("13800138000"),
        ))
    return headers, uid


@pytest.mark.parametrize("path", RETIRED_PATHS)
def test_retired_email_and_password_entrypoints_are_unreachable(client, monkeypatch, path):
    headers, _ = login(client)
    # Old preview/mock flags must not restore retired routes or send a message.
    runtime = client.app.state.runtime
    runtime.settings.registration_email_mock_enabled = True
    runtime.settings.mail_mode = "preview"
    def unexpected_delivery(*args, **kwargs):
        pytest.fail("Removed email entry points must not send messages")
    monkeypatch.setattr("app.providers.mail.smtplib.SMTP", unexpected_delivery)
    monkeypatch.setattr("app.providers.mail.smtplib.SMTP_SSL", unexpected_delivery)
    for authorization in ({}, headers):
        response = client.post(path, headers=authorization, json={
            "email": "legacy@example.test", "code": "123456", "agreed": True,
            "password": "Legacy-secure-password-2026", "challenge_id": "old-challenge",
        })
        assert response.status_code == 404
    with runtime.db.session() as db:
        assert db.scalar(select(func.count()).select_from(EmailChallenge)) == 0


def test_openapi_does_not_advertise_email_flows(client):
    schema = client.get("/openapi.json").json()
    assert all(path not in schema["paths"] for path in RETIRED_PATHS)
    assert not any(name.startswith("Email") or name == "PasswordReset" for name in schema["components"]["schemas"])


def test_legacy_sessions_and_profile_updates_preserve_existing_account_data(client):
    headers, uid = legacy_account(client)
    runtime = client.app.state.runtime
    before = data(client.get("/api/v1/users/me", headers=headers))
    assert "email" not in before and "has_password" not in before
    assert before["contact_phone"] == "13800138000"
    updated = data(client.patch("/api/v1/users/me/avatar", headers=headers,
                                json={"system_avatar_key": "avatar-02"}))
    assert updated["id"] == uid and updated["system_avatar_key"] == "avatar-02"
    data(client.patch("/api/v1/users/me/contact", headers=headers, json={"phone": "13900139000"}))
    with runtime.db.session() as db:
        account = db.scalar(select(UserAccount).where(UserAccount.user_id == uid))
        assert runtime.security.decrypt(account.email_encrypted) == "legacy@example.test"
        assert account.password_hash and account.auth_version == 0
    other, _ = login(client, "other")
    assert data(client.get("/api/v1/users/me", headers=other))["contact_phone"] is None


def test_account_deletion_still_erases_historical_credentials_and_contact_details(client):
    headers, uid = legacy_account(client)
    data(client.delete("/api/v1/users/me/data", headers=headers), 202)
    assert client.get("/api/v1/users/me", headers=headers).status_code == 401
    with client.app.state.runtime.db.session() as db:
        account = db.scalar(select(UserAccount).where(UserAccount.user_id == uid))
        assert account.email_hash is None and account.email_encrypted is None
        assert account.password_hash is None and account.phone_encrypted is None
