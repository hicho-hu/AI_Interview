import pytest
from sqlalchemy import func, select

from app.db.growth_models import ReferralRegistration
from app.db.models import Usage
from app.modules.sharing.service import WELCOME_OFFER, ShareService
from app.schemas.sharing import ShareCreate
from tests.conftest import data, login
from tests.test_phone_accounts import register
from tests.test_phone_accounts import sms as sms  # noqa: F401
from tests.test_wechat_accounts import begin, complete, phone_code
from tests.test_wechat_accounts import wechat as wechat  # noqa: F401


@pytest.mark.parametrize("channel", ["wechat", "phone"])
def test_shared_invitation_grants_current_admin_rewards_and_welcome_once(client, sms, wechat, channel):
    inviter, uid = login(client, "inviting-owner")
    config = {"enabled": True, "threshold": 1,
              "inviter_rewards": {"TEXT": 2, "VOICE": 1, "VIDEO": 0},
              "invitee_rewards": {"TEXT": 0, "VOICE": 1, "VIDEO": 1}, "reason": "验证小程序邀请奖励"}
    data(client.put("/api/v1/admin/invitations/config", headers=sms["root"], json=config))
    invitation = data(client.get("/api/v1/invitations/me", headers=inviter))
    shared = data(client.post("/api/v1/shares", headers={**inviter, "Idempotency-Key": "invite-share"},
                              json={"scene": "INVITE"}))
    assert shared["invite_code"] == invitation["code"] and WELCOME_OFFER in shared["title"]
    visit = data(client.post(f"/api/v1/shares/{shared['token']}/visits",
                             json={"visitor_id": "mini-invitation-visitor-00001"}))
    if channel == "wechat":
        pending = begin(client, "invited-wechat")
        proof = {**phone_code(client, sms, pending), "invite_code": invitation["code"]}
        result = data(complete(client, proof))
        assert data(complete(client, proof)) == result
        guest = {"Authorization": "Bearer " + result["access_token"]}
    else:
        guest, result, payload = register(client, sms, invite_code=invitation["code"])
        assert data(client.post("/api/v1/auth/phone-register", headers={"Idempotency-Key": "register-13800138000"},
                                json=payload)) == result
    assert result["user"]["universal_interviews"] == 3
    assert result["user"]["interview_credits"] == config["invitee_rewards"]
    awarded = data(client.get("/api/v1/billing/entitlements", headers=inviter))
    assert awarded["interview_credits"] == config["inviter_rewards"]
    claim = {**visit, "visitor_id": "mini-invitation-visitor-00001"}
    for _ in range(2):
        data(client.post(f"/api/v1/shares/{shared['token']}/claim", headers=guest, json=claim))
    summary = data(client.get("/api/v1/invitations/me", headers=inviter))
    assert summary["valid_invites"] == 1 and len(summary["reward_records"]) == 1
    with client.app.state.runtime.db.session() as db:
        assert db.scalar(select(func.count()).select_from(ReferralRegistration).where(
            ReferralRegistration.inviter_id == uid)) == 1
        for user_id, kind in [(uid, "INVITER_REWARD"), (result["user"]["id"], "INVITEE_REWARD"),
                              (result["user"]["id"], "WELCOME")]:
            assert db.scalar(select(func.count()).select_from(Usage).where(
                Usage.user_id == user_id, Usage.usage_type == kind)) == 1


def test_old_share_snapshots_receive_the_offer_without_rewriting_private_content(client):
    from app.db import share_repository as repo

    owner, uid = login(client)
    rt = client.app.state.runtime
    with rt.db.session() as db:
        svc = ShareService(rt, db, uid)
        result = svc.create(ShareCreate(scene="INVITE"), "old")
        row = repo.get_link(db, result["token"])
        old = svc.decrypt_json(row["snapshot_encrypted"])
        old["title"] = "旧版邀请文案"
        old.pop("welcome_offer", None)
        repo.update(db, "share_links", row["id"], snapshot_encrypted=svc.encrypt_json(old))
    response = data(client.get("/api/v1/shares/" + result["token"]))
    assert response["title"].startswith(WELCOME_OFFER) and response["welcome_offer"] == WELCOME_OFFER
    assert not {"user_id", "source_id", "nickname", "score"} & response.keys()
