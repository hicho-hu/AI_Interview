import copy
from concurrent.futures import ThreadPoolExecutor
from datetime import timedelta

import pytest
from sqlalchemy import func, select, update

from app.core.errors import BusinessError
from app.core.security import utcnow
from app.db.growth_models import UserAccount
from app.db.models import Usage, User
from app.db.sms_models import SMSChallenge, SMSTemplateConfig
from app.modules.accounts.phone import PhoneAccountService
from app.modules.messaging.management import PURPOSES
from app.schemas.sms import PhoneRegister, PublicSMSCode
from tests.conftest import data, login
from tests.test_admin import admin_login

PASSWORD = "Phone-test-password-2026"


@pytest.fixture
def sms(client, monkeypatch):
    runtime = client.app.state.runtime
    runtime.settings.sms_aliyun_access_key_id = "sms-private-key"
    runtime.settings.sms_aliyun_access_key_secret = "sms-private-secret"
    assets = {"signatures": [{"SignName": "天天AI面试", "AuditStatus": "AUDIT_STATE_PASS"}],
              "templates": [{"TemplateCode": f"SMS_{index}", "TemplateName": name,
                  "AuditStatus": "AUDIT_STATE_PASS", "OuterTemplateType": 0,
                  "SignatureName": "天天AI面试", "TemplateContent": "验证码${code}，5分钟内有效。"}
                  for index, name in enumerate(PURPOSES.values(), 1)]}
    calls = []
    monkeypatch.setattr("app.providers.sms.AliyunSMS.account_assets", lambda self: copy.deepcopy(assets))

    def deliver(provider, phone, code, reference=""):
        calls.append({"phone": phone, "code": code, "reference": reference, "template_code": provider.settings.sms_template_code})
        return {"delivery": "aliyun", "biz_id": "receipt-" + reference, "request_id": "test-request"}
    monkeypatch.setattr("app.providers.sms.AliyunSMS.send_code", deliver)
    root, _ = admin_login(client)
    configured = data(client.post("/api/v1/admin/sms/sync", headers=root, json={"reason": "同步审核通过的短信模板"}))
    assert len(configured["initialized_purposes"]) == 5
    data(client.put("/api/v1/admin/sms/channel", headers={**root, "Idempotency-Key": "enable"},
                    json={"enabled": True, "reason": "启用短信账号功能"}))
    return {"root": root, "calls": calls, "assets": assets}


def send(client, sms, phone, purpose, key, headers=None, role="TARGET"):
    body = {"phone": phone, "purpose": purpose, **({"phone_role": role} if headers else {"agreed": True})}
    result = data(client.post("/api/v1/users/me/sms-code" if headers else "/api/v1/auth/sms-code",
        headers={**(headers or {}), "Idempotency-Key": key}, json=body))
    call = next(r for r in reversed(sms["calls"]) if r["reference"] == result["challenge_id"])
    return {"phone": phone, "challenge_id": result["challenge_id"], "code": call["code"]}


def register(client, sms, phone="13800138000", **extra):
    proof = send(client, sms, phone, "REGISTER", "send-register-" + phone)
    payload = {**proof, "password": PASSWORD, "agreed": True, **extra}
    result = data(client.post("/api/v1/auth/phone-register", headers={"Idempotency-Key": "register-" + phone}, json=payload), 201)
    return {"Authorization": "Bearer " + result["access_token"]}, result, payload


def age_sends(client):
    with client.app.state.runtime.db.session() as db:
        db.execute(update(SMSChallenge).values(created_at=utcnow() - timedelta(seconds=61)))


def test_registration_is_verified_encrypted_idempotent_and_grants_welcome_once(client, sms):
    headers, result, payload = register(client, sms)
    assert result["user"]["phone_verified"] and result["user"]["login_phone"] == payload["phone"]
    assert "email" not in result["user"] and result["user"]["has_phone_password"]
    repeated = data(client.post("/api/v1/auth/phone-register", headers={"Idempotency-Key": "register-" + payload["phone"]}, json=payload), 201)
    assert repeated == result
    assert client.post("/api/v1/auth/phone-register", headers={"Idempotency-Key": "another"}, json=payload).status_code == 400
    assert client.post("/api/v1/auth/phone-register", headers={"Idempotency-Key": "register-" + payload["phone"]}, json={**payload, "nickname": "换参"}).status_code == 409
    assert data(client.get("/api/v1/users/me", headers=headers))["id"] == result["user"]["id"]
    with client.app.state.runtime.db.session() as db:
        assert db.scalar(select(func.count()).select_from(User)) == 1
        assert db.scalar(select(func.count()).select_from(Usage).where(Usage.usage_type == "WELCOME")) == 1
        account = db.scalar(select(UserAccount))
        assert payload["phone"] not in account.login_phone_encrypted and account.password_hash != PASSWORD
        challenge = db.get(SMSChallenge, payload["challenge_id"])
        assert challenge.code_hash != payload["code"] and challenge.status == "USED"


def test_login_and_password_recovery_use_separate_templates_and_revoke_sessions(client, sms):
    original, result, _ = register(client, sms)
    signed = data(client.post("/api/v1/auth/phone-password-login", json={"phone": "13800138000", "password": PASSWORD, "agreed": True}))
    assert signed["user"]["id"] == result["user"]["id"]
    age_sends(client)
    proof = send(client, sms, "13800138000", "LOGIN", "send-login")
    otp = data(client.post("/api/v1/auth/phone-login", headers={"Idempotency-Key": "login"}, json={**proof, "agreed": True}))
    assert otp["user"]["id"] == result["user"]["id"]
    age_sends(client)
    recovery = send(client, sms, "13800138000", "RESET_PASSWORD", "send-reset")
    assert client.post("/api/v1/auth/phone-login", headers={"Idempotency-Key": "wrong-purpose"}, json={**recovery, "agreed": True}).status_code == 400
    reset = data(client.post("/api/v1/auth/phone-password-reset", headers={"Idempotency-Key": "reset"},
                            json={**recovery, "new_password": "Updated-phone-password-2026"}))
    assert reset["user"]["id"] == result["user"]["id"]
    assert client.get("/api/v1/users/me", headers=original).status_code == 401
    assert client.post("/api/v1/auth/phone-password-login", json={"phone": "13800138000", "password": PASSWORD, "agreed": True}).status_code == 401
    assert client.post("/api/v1/auth/phone-password-login", json={"phone": "13800138000", "password": "Updated-phone-password-2026", "agreed": True}).status_code == 200
    assert len({row["template_code"] for row in sms["calls"]}) == 3


def test_wrong_codes_are_persistently_limited_and_not_rolled_back_on_http_errors(client, sms):
    proof = send(client, sms, "13800138000", "REGISTER", "send-bad-codes")
    wrong = "000000" if proof["code"] != "000000" else "111111"
    payload = {**proof, "code": wrong, "password": PASSWORD, "agreed": True}
    for index in range(5):
        assert client.post("/api/v1/auth/phone-register", headers={"Idempotency-Key": f"attempt-{index}"}, json=payload).status_code == 400
    assert client.post("/api/v1/auth/phone-register", headers={"Idempotency-Key": "correct-after-lock"}, json={**payload, "code": proof["code"]}).status_code == 429
    with client.app.state.runtime.db.session() as db:
        challenge = db.get(SMSChallenge, proof["challenge_id"])
        assert challenge.attempts == 5 and challenge.status == "LOCKED"
        assert db.scalar(select(func.count()).select_from(User)) == 0


def test_send_deduplication_and_durable_limits_survive_cache_reset(client, sms):
    proof = send(client, sms, "13800138000", "REGISTER", "same-send")
    again = data(client.post("/api/v1/auth/sms-code", headers={"Idempotency-Key": "same-send"},
                            json={"phone": "13800138000", "purpose": "REGISTER", "agreed": True}))
    assert again["challenge_id"] == proof["challenge_id"] and len(sms["calls"]) == 1
    assert client.post("/api/v1/auth/sms-code", headers={"Idempotency-Key": "same-send"},
                       json={"phone": "13900139000", "purpose": "REGISTER", "agreed": True}).status_code == 409
    client.app.state.runtime.cache.local.clear()
    assert client.post("/api/v1/auth/sms-code", headers={"Idempotency-Key": "new-send"},
                       json={"phone": "13800138000", "purpose": "REGISTER", "agreed": True}).status_code == 429
    assert len(sms["calls"]) == 1


def test_provider_timeout_is_unknown_and_never_automatically_resends(client, sms, monkeypatch):
    calls = []
    def timeout(*args, **kwargs):
        calls.append(True)
        raise BusinessError("SMS_UNAVAILABLE", "短信暂不可用", 503)
    monkeypatch.setattr("app.providers.sms.AliyunSMS.send_code", timeout)
    body = {"phone": "13800138000", "purpose": "REGISTER", "agreed": True}
    first = data(client.post("/api/v1/auth/sms-code", headers={"Idempotency-Key": "timeout"}, json=body))
    assert first["delivery_status"] == "UNKNOWN"
    second = data(client.post("/api/v1/auth/sms-code", headers={"Idempotency-Key": "timeout"}, json=body))
    assert second["challenge_id"] == first["challenge_id"] and len(calls) == 1


def test_binding_and_changing_phone_preserve_owner_and_require_both_numbers(client, sms):
    headers, uid = login(client, "existing-wechat-or-legacy")
    other, _ = login(client, "other-owner")
    proof = send(client, sms, "13800138000", "BIND_PHONE", "send-bind", headers)
    assert client.post("/api/v1/users/me/phone-binding", headers={**other, "Idempotency-Key": "steal-bind"}, json=proof).status_code == 400
    bound = data(client.post("/api/v1/users/me/phone-binding", headers={**headers, "Idempotency-Key": "bind"}, json={**proof, "new_password": PASSWORD}))
    assert bound["user"]["id"] == uid
    recovered = data(client.post("/api/v1/users/me/phone-binding", headers={**headers, "Idempotency-Key": "bind"}, json={**proof, "new_password": PASSWORD}))
    assert recovered == bound  # Retry after a lost response works with the original, now-replaced token.
    assert client.post("/api/v1/users/me/phone-binding", headers={**headers, "Idempotency-Key": "unrelated"}, json=proof).status_code == 401
    assert client.get("/api/v1/users/me", headers=headers).status_code == 401
    auth = {"Authorization": "Bearer " + bound["access_token"]}
    age_sends(client)
    old = send(client, sms, "13800138000", "CHANGE_PHONE", "send-old", auth, "CURRENT")
    new = send(client, sms, "13900139000", "CHANGE_PHONE", "send-new", auth)
    body = {**new, "current_challenge_id": old["challenge_id"], "current_code": old["code"]}
    wrong = "000000" if old["code"] != "000000" else "111111"
    assert client.post("/api/v1/users/me/phone-change", headers={**auth, "Idempotency-Key": "bad-old"}, json={**body, "current_code": wrong}).status_code == 400
    changed = data(client.post("/api/v1/users/me/phone-change", headers={**auth, "Idempotency-Key": "change"}, json=body))
    assert changed["user"]["id"] == uid and changed["user"]["login_phone"] == "13900139000"
    assert client.get("/api/v1/users/me", headers=auth).status_code == 401
    assert client.post("/api/v1/auth/phone-password-login", json={"phone": "13900139000", "password": PASSWORD, "agreed": True}).status_code == 200
    assert client.post("/api/v1/auth/phone-password-login", json={"phone": "13800138000", "password": PASSWORD, "agreed": True}).status_code == 401


def test_unverified_contacts_are_never_auto_converted_into_login_identities(client, sms):
    legacy, legacy_uid = login(client, "legacy-contact-only")
    data(client.patch("/api/v1/users/me/contact", headers=legacy, json={"phone": "13800138000"}))
    registered, result, _ = register(client, sms)
    assert result["user"]["id"] != legacy_uid
    assert not data(client.get("/api/v1/users/me", headers=legacy))["phone_verified"]
    age_sends(client)
    assert client.post("/api/v1/users/me/sms-code", headers={**legacy, "Idempotency-Key": "bind-claimed"},
                       json={"phone": "13800138000", "purpose": "BIND_PHONE"}).status_code == 409
    data(client.delete("/api/v1/users/me/data", headers=registered), 202)
    with client.app.state.runtime.db.session() as db:
        account = db.scalar(select(UserAccount).where(UserAccount.user_id == result["user"]["id"]))
        assert account.login_phone_hash is None and account.login_phone_encrypted is None
        row = db.scalar(select(SMSChallenge))
        assert row.phone_encrypted is None and row.code_hash == "" and row.result_encrypted is None


def test_template_management_is_versioned_validated_audited_and_permissioned(client, sms):
    root = sms["root"]
    sync = data(client.post("/api/v1/admin/sms/sync", headers={**root, "Idempotency-Key": "sync-again"}, json={"reason": "更新阿里云审核状态"}))
    assert sync["initialized_purposes"] == []
    login_row = next(r for r in sync["purposes"] if r["purpose"] == "LOGIN")
    payload = {key: login_row[key] for key in ("enabled", "sign_name", "template_code", "code_variable", "template_params", "ttl_seconds")}
    payload.update(enabled=False, reason="暂停短信登录但保留注册配置")
    saved = data(client.put("/api/v1/admin/sms/templates/LOGIN", headers={**root, "Idempotency-Key": "edit"}, json=payload))
    repeated = data(client.put("/api/v1/admin/sms/templates/LOGIN", headers={**root, "Idempotency-Key": "edit"}, json=payload))
    assert saved == repeated and saved["version"] == 2
    assert not data(client.get("/api/v1/auth/methods"))["purposes"]["LOGIN"]
    assert data(client.get("/api/v1/auth/methods"))["purposes"]["REGISTER"]
    assert client.put("/api/v1/admin/sms/templates/LOGIN", headers={**root, "Idempotency-Key": "bad-vars"},
                      json={**payload, "code_variable": "wrong"}).status_code == 422
    auditor, _ = admin_login(client, "auditor", "AUDITOR")
    data(client.get("/api/v1/admin/sms/status", headers=auditor))
    assert client.put("/api/v1/admin/sms/templates/LOGIN", headers=auditor, json=payload).status_code == 403
    audit = data(client.get("/api/v1/admin/sms/audit-logs", headers=root))
    assert any(r["action"] == "SMS_TEMPLATE_CONFIGURED" for r in audit["items"])
    with client.app.state.runtime.db.session() as db:
        assert db.scalar(select(func.count()).select_from(SMSTemplateConfig)) == 6


def test_sms_records_are_masked_and_never_expose_codes_or_tokens(client, sms):
    register(client, sms)
    records = data(client.get("/api/v1/admin/sms/records", headers=sms["root"]))
    assert records["items"][0]["phone"] == "138****8000"
    assert "code_hash" not in records["items"][0] and "result_encrypted" not in records["items"][0]
    text = str(records)
    assert "13800138000" not in text and "sms-private-key" not in text and "access_token" not in text


def test_concurrent_send_keys_share_one_durable_reservation_on_mysql(client, sms):
    runtime = client.app.state.runtime
    if runtime.db.engine.dialect.name != "mysql":
        pytest.skip("真实MySQL行锁并发验证")
    body = PublicSMSCode(phone="13800138000", purpose="REGISTER", agreed=True)
    def send_once(_):
        return PhoneAccountService(runtime).send_code(body, "concurrent-send")["challenge_id"]
    with ThreadPoolExecutor(max_workers=3) as pool:
        ids = list(pool.map(send_once, range(3)))
    assert len(set(ids)) == 1 and len(sms["calls"]) == 1


def test_concurrent_registration_retries_grant_one_account_and_one_welcome_on_mysql(client, sms):
    runtime = client.app.state.runtime
    if runtime.db.engine.dialect.name != "mysql":
        pytest.skip("真实MySQL行锁并发验证")
    proof = send(client, sms, "13800138000", "REGISTER", "concurrent-signup-sms")
    body = PhoneRegister(**proof, password=PASSWORD, agreed=True)
    def complete(_):
        return PhoneAccountService(runtime).consume(body, "REGISTER", "concurrent-signup")["user"]["id"]
    with ThreadPoolExecutor(max_workers=3) as pool:
        ids = list(pool.map(complete, range(3)))
    assert len(set(ids)) == 1
    with runtime.db.session() as db:
        assert db.scalar(select(func.count()).select_from(User)) == 1
        assert db.scalar(select(func.count()).select_from(Usage).where(Usage.usage_type == "WELCOME")) == 1
