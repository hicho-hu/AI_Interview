from concurrent.futures import ThreadPoolExecutor
from datetime import timedelta
from pathlib import Path

import pytest
from alembic.config import Config
from sqlalchemy import func, inspect, select

from alembic import command
from app.core.errors import BusinessError
from app.core.security import utcnow
from app.db.growth_models import UserAccount
from app.db.models import Consent, Usage, User
from app.db.sms_models import SMSChallenge
from app.db.wechat_models import WeChatIdentity, WeChatLoginRequest
from app.modules.identity.wechat import WeChatIdentityService
from app.providers.wechat import WeChatProvider
from app.schemas.wechat import WeChatPhoneRegister
from scripts.export_schema_sql import render_wechat_sql
from tests.conftest import data
from tests.test_phone_accounts import age_sends, register
from tests.test_phone_accounts import sms as sms  # noqa: F401


@pytest.fixture
def wechat(client, monkeypatch):
    calls = []
    settings = client.app.state.runtime.settings
    settings.wechat_app_id, settings.wechat_app_secret = "test-mini-app", "private-wechat-secret"

    def exchange(_self, code):
        calls.append(code)
        return "private-openid-" + code.split(":")[0]

    monkeypatch.setattr(WeChatProvider, "exchange", exchange)
    return calls


def begin(client, identity="wx-one", key=None):
    return data(client.post("/api/v1/auth/wechat-login", headers={"Idempotency-Key": key or identity},
                            json={"code": identity, "nickname": "微信练习者"}))


def phone_code(client, sms, pending, phone="13800138000", key="wx-send"):
    response = data(client.post("/api/v1/auth/wechat-phone-code", headers={"Idempotency-Key": key},
        json={"registration_ticket": pending["registration_ticket"], "phone": phone, "agreed": True}))
    call = next(r for r in sms["calls"] if r["reference"] == response["challenge_id"])
    return {"registration_ticket": pending["registration_ticket"], "phone": phone,
            "challenge_id": response["challenge_id"], "code": call["code"], "agreed": True,
            "policy_version": "1.0", "nickname": "手机注册练习者"}


def complete(client, proof, key="wx-complete"):
    return client.post("/api/v1/auth/wechat-phone-register", headers={"Idempotency-Key": key}, json=proof)


def test_new_wechat_has_no_user_token_or_credits_before_phone(client, wechat):
    pending = begin(client)
    assert pending["requires_phone_registration"] and "access_token" not in pending
    assert 0 < pending["expires_in"] <= 600
    assert begin(client)["registration_ticket"] == pending["registration_ticket"] and len(wechat) == 1
    assert client.get("/api/v1/users/me", headers={"Authorization": "Bearer " + pending["registration_ticket"]}).status_code == 401
    with client.app.state.runtime.db.session() as db:
        assert db.scalar(select(func.count()).select_from(User)) == 0
        assert db.scalar(select(func.count()).select_from(Usage)) == 0
        identity = db.scalar(select(WeChatIdentity))
        request = db.scalar(select(WeChatLoginRequest))
        assert identity.user_id is None and "private-openid" not in identity.subject_hash
        assert request.ticket_hash != pending["registration_ticket"]
        assert pending["registration_ticket"] not in request.result_encrypted
    changed = client.post("/api/v1/auth/wechat-login", headers={"Idempotency-Key": "wx-one"},
                          json={"code": "another-code"})
    assert changed.status_code == 409


def test_phone_registration_is_shared_with_web_and_rewards_once(client, wechat, sms):
    proof = phone_code(client, sms, begin(client))
    result = data(complete(client, proof))
    assert result["user"]["phone_verified"] and result["consents_recorded"]
    assert result["is_new_user"] is True
    assert result["user"]["uid"].isdigit() and int(result["user"]["uid"]) >= 10_000_000
    assert data(complete(client, proof)) == result
    assert complete(client, {**proof, "nickname": "同键换参"}).status_code == 409
    rt = client.app.state.runtime
    with rt.db.session() as db:
        assert db.scalar(select(func.count()).select_from(User)) == 1
        assert db.scalar(select(func.count()).select_from(Usage).where(Usage.usage_type == "WELCOME")) == 1
        assert set(db.scalars(select(Consent.consent_type))) == {"PRIVACY", "TERMS", "AI_PROCESSING"}
        assert db.scalar(select(WeChatIdentity)).user_id == result["user"]["id"]
    age_sends(client)
    sent = data(client.post("/api/v1/auth/sms-code", headers={"Idempotency-Key": "web-sms-login"},
        json={"phone": proof["phone"], "purpose": "LOGIN", "agreed": True}))
    code = next(row["code"] for row in sms["calls"] if row["reference"] == sent["challenge_id"])
    web = data(client.post("/api/v1/auth/phone-login", headers={"Idempotency-Key": "web-login"},
        json={"phone": proof["phone"], "challenge_id": sent["challenge_id"], "code": code, "agreed": True}))
    assert web["user"]["uid"] == result["user"]["uid"]
    again = begin(client, "wx-one:next", "next-code")
    assert again["user"]["uid"] == result["user"]["uid"] and "registration_ticket" not in again


def test_existing_web_phone_links_without_duplicate_user_or_reward(client, wechat, sms):
    _, web, _ = register(client, sms)
    age_sends(client)
    pending = begin(client)
    proof = phone_code(client, sms, pending)
    result = data(complete(client, proof))
    assert result["user"]["uid"] == web["user"]["uid"]
    assert result["is_new_user"] is False
    assert result["user"]["remaining_interviews"] == web["user"]["remaining_interviews"]
    with client.app.state.runtime.db.session() as db:
        assert db.scalar(select(func.count()).select_from(User)) == 1
        assert db.scalar(select(func.count()).select_from(Usage).where(Usage.usage_type == "WELCOME")) == 1


def test_wechat_sms_cannot_be_consumed_by_web_or_another_ticket(client, wechat, sms):
    pending = begin(client)
    proof = phone_code(client, sms, pending)
    foreign = begin(client, "wx-other")
    assert complete(client, {**proof, "registration_ticket": foreign["registration_ticket"]}).status_code == 400
    web = {key:proof[key] for key in ("phone", "challenge_id", "code", "agreed")}
    web["password"] = "valid-password-2026"
    assert client.post("/api/v1/auth/phone-register", headers={"Idempotency-Key": "cross-scope"}, json=web).status_code == 400
    assert complete(client, proof).status_code == 200


def test_bad_codes_persist_attempts_and_expired_tickets_cannot_register(client, wechat, sms):
    pending = begin(client)
    proof = phone_code(client, sms, pending)
    wrong = "000001" if proof["code"] != "000001" else "000002"
    for index in range(5):
        assert complete(client, {**proof, "code": wrong}, "bad-" + str(index)).status_code == 400
    assert complete(client, proof, "correct-after-lock").status_code == 429
    with client.app.state.runtime.db.session() as db:
        assert db.get(SMSChallenge, proof["challenge_id"]).attempts == 5
        assert db.scalar(select(func.count()).select_from(User)) == 0
        request = db.scalar(select(WeChatLoginRequest))
        request.expires_at = utcnow() - timedelta(seconds=1)
    assert complete(client, proof, "expired").status_code == 401


def test_a_wechat_identity_cannot_be_rebound_by_another_pending_ticket(client, wechat, sms):
    first, second = begin(client, "same:one"), begin(client, "same:two")
    left = phone_code(client, sms, first, "13800138000", "left")
    right = phone_code(client, sms, second, "13900139000", "right")
    data(complete(client, left, "complete-left"))
    assert complete(client, right, "complete-right").status_code == 409
    with client.app.state.runtime.db.session() as db:
        assert db.scalar(select(func.count()).select_from(User)) == 1


def test_legacy_wechat_account_keeps_uid_and_existing_credits(client, wechat):
    rt = client.app.state.runtime
    with rt.db.session() as db:
        user = User(openid_hash=rt.security.identity_hash("wechat:private-openid-legacy"), nickname="原有微信用户", credits=8)
        db.add(user)
        db.flush()
        uid = user.id
    result = begin(client, "legacy")
    assert result["user"]["id"] == uid and result["user"]["remaining_interviews"] == 8
    with rt.db.session() as db:
        assert db.scalar(select(func.count()).select_from(Usage)) == 0


def test_disabled_legacy_identity_and_provider_rejection_are_durable(client, wechat, monkeypatch):
    rt = client.app.state.runtime
    with rt.db.session() as db:
        db.add(User(openid_hash=rt.security.identity_hash("wechat:private-openid-frozen"),
                    nickname="冻结用户", status="FROZEN", credits=0))
    for _ in range(2):
        response = client.post("/api/v1/auth/wechat-login", headers={"Idempotency-Key": "frozen"}, json={"code": "frozen"})
        assert response.status_code == 403
    assert len(wechat) == 1
    calls = []

    def reject(_self, code):
        calls.append(code)
        raise BusinessError("AUTH_WECHAT_REJECTED", "凭证已使用", 401)

    monkeypatch.setattr(WeChatProvider, "exchange", reject)
    for _ in range(2):
        assert client.post("/api/v1/auth/wechat-login", headers={"Idempotency-Key": "rejected"},
                           json={"code": "invalid"}).status_code == 401
    assert len(calls) == 1


def test_policy_agreement_is_required_and_deletion_clears_wechat_receipts(client, wechat, sms):
    proof = phone_code(client, sms, begin(client))
    assert complete(client, {**proof, "agreed": False}).status_code == 422
    assert complete(client, {**proof, "policy_version": "older"}).status_code == 409
    result = data(complete(client, proof))
    headers = {"Authorization": "Bearer " + result["access_token"]}
    data(client.delete("/api/v1/users/me/data", headers=headers), 202)
    with client.app.state.runtime.db.session() as db:
        row = db.scalar(select(WeChatIdentity))
        request = db.scalar(select(WeChatLoginRequest))
        assert row.user_id is None
        assert request.result_encrypted is None and request.ticket_hash is None
        assert db.scalar(select(UserAccount)).login_phone_hash is None
    assert complete(client, proof).status_code == 401


def test_wechat_migration_round_trip_and_guard(client):
    rt = client.app.state.runtime
    cfg = Config("alembic.ini")
    cfg.attributes["database_url"] = rt.settings.database_url
    command.downgrade(cfg, "p5e9a718bd04")
    assert "wechat_identities" not in inspect(rt.db.engine).get_table_names()
    command.upgrade(cfg, "head")
    command.check(cfg)
    inspector = inspect(rt.db.engine)
    assert "context_hash" in {r["name"] for r in inspector.get_columns("sms_challenges")}
    if rt.db.engine.dialect.name == "mysql":
        for table in ("wechat_identities", "wechat_login_requests"):
            assert inspector.get_table_comment(table)["text"]
            assert all(r["comment"] for r in inspector.get_columns(table))


def test_deletion_clears_wechat_phone_proof_after_phone_was_changed(client, wechat, sms):
    proof = phone_code(client, sms, begin(client))
    result = data(complete(client, proof))
    rt = client.app.state.runtime
    with rt.db.session() as db:
        account = db.scalar(select(UserAccount))
        account.login_phone_hash = rt.security.identity_hash("login-phone:13900139000")
        account.login_phone_encrypted = rt.security.encrypt("13900139000")
    data(client.delete("/api/v1/users/me/data", headers={"Authorization": "Bearer " + result["access_token"]}), 202)
    with rt.db.session() as db:
        challenge = db.get(SMSChallenge, proof["challenge_id"])
        assert challenge.phone_encrypted is None and challenge.result_encrypted is None
        assert challenge.context_hash is None and challenge.status == "ERASED"


def test_wechat_sql_is_reproducible():
    sql = render_wechat_sql()
    assert sql == Path("docs/sql/update_20261215_wechat_accounts_mysql.sql").read_text()
    assert "COMMENT" in sql and "context_hash" in sql and "q6fa829ce15" in sql
    assert "private-wechat-secret" not in sql


def test_wechat_downgrade_refuses_to_discard_bound_identities(client, wechat, sms):
    data(complete(client, phone_code(client, sms, begin(client))))
    cfg = Config("alembic.ini")
    cfg.attributes["database_url"] = client.app.state.runtime.settings.database_url
    with pytest.raises(RuntimeError, match="不能直接降级"):
        command.downgrade(cfg, "p5e9a718bd04")
    assert "wechat_identities" in inspect(client.app.state.runtime.db.engine).get_table_names()


def test_concurrent_wechat_completion_creates_one_user_and_one_welcome(client, wechat, sms):
    rt = client.app.state.runtime
    if rt.db.engine.dialect.name != "mysql":
        pytest.skip("真实并发账号注册使用MySQL行锁和唯一索引验证")
    proof = WeChatPhoneRegister(**phone_code(client, sms, begin(client)))
    with ThreadPoolExecutor(max_workers=3) as pool:
        results = list(pool.map(lambda _: WeChatIdentityService(rt).register(proof, "one-registration"), range(3)))
    assert results[0] == results[1] == results[2]
    with rt.db.session() as db:
        assert db.scalar(select(func.count()).select_from(User)) == 1
        assert db.scalar(select(func.count()).select_from(Usage).where(Usage.usage_type == "WELCOME")) == 1
