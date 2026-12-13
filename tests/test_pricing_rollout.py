import pytest
from sqlalchemy import func, select

from app.db.admin_models import AdminAudit, Product
from app.db.models import Order, User
from app.modules.billing.catalog_rollout import rollout_catalog
from tests.conftest import data, interview, login
from tests.test_admin import admin_login


def test_default_catalog_has_six_coherent_plans_with_explicit_vip_and_lifetime_credits(client):
    headers, _ = login(client)
    items = {r["code"]: r for r in data(client.get("/api/v1/billing/products", headers=headers))["items"]}
    assert set(items) == {"SINGLE", "STARTER_TRIAL", "STARTER", "PACK_10", "MONTHLY", "VIP_MONTHLY"}
    assert (items["SINGLE"]["amount_minor"], items["SINGLE"]["interview_credits"]) == (990, None)
    for code, amount, days, credits in (
        ("STARTER_TRIAL", 990, 1, {"TEXT": 1, "VOICE": 1, "VIDEO": 1}),
        ("STARTER", 1990, 7, {"TEXT": 1, "VOICE": 1, "VIDEO": 1}),
        ("PACK_10", 5990, 30, {"TEXT": 4, "VOICE": 4, "VIDEO": 2}),
        ("MONTHLY", 12900, 90, {"TEXT": 8, "VOICE": 8, "VIDEO": 4}),
    ):
        row = items[code]
        assert (row["amount_minor"], row["vip_days"], row["validity_days"]) == (amount, days, days)
        assert row["credits"] == sum(credits.values()) and row["interview_credits"] == credits
        assert "一次性到账" in row["description"] and "长期有效" in row["description"]
    assert items["VIP_MONTHLY"]["amount_minor"] == 2990
    assert items["VIP_MONTHLY"]["vip_days"] == 30 and items["VIP_MONTHLY"]["credits"] == 0
    assert all(row["original_minor"] == row["amount_minor"] for row in items.values())


def test_retired_catalog_does_not_reenable_fallback_skus_and_pending_orders_keep_their_snapshot(client):
    headers, _ = login(client)
    old = data(
        client.post(
            "/api/v1/billing/orders",
            headers={**headers, "Idempotency-Key": "old"},
            json={"product_code": "SINGLE"},
        )
    )
    admin, _ = admin_login(client)
    payload = {
        "code": "ONLY_LIVE",
        "name": "运营发布商品",
        "kind": "PACK",
        "amount_minor": 1000,
        "original_minor": 1000,
        "credits": 2,
        "validity_days": 30,
        "reason": "测试关闭默认兜底购买入口",
    }
    draft = data(client.post("/api/v1/admin/products", headers=admin, json=payload))
    data(
        client.post(
            f"/api/v1/admin/products/{draft['id']}/publish", headers=admin, json={"reason": "发布测试商品"}
        )
    )
    denied = client.post(
        "/api/v1/billing/orders",
        headers={**headers, "Idempotency-Key": "bypass"},
        json={"product_code": "SINGLE"},
    )
    assert denied.status_code == 404
    data(
        client.post(
            f"/api/v1/admin/products/{draft['id']}/offline", headers=admin, json={"reason": "下线测试商品"}
        )
    )
    assert data(client.get("/api/v1/billing/products", headers=headers))["items"] == []
    paid = data(
        client.post(
            f"/api/v1/billing/orders/{old['id']}/dev-pay", headers={**headers, "Idempotency-Key": "pay-old"}
        )
    )
    assert paid["amount_minor"] == 990 and paid["credits"] == 1


def test_rollout_is_versioned_idempotent_and_preserves_existing_purchases(client):
    headers, uid = login(client)
    admin_headers, _ = admin_login(client)
    old_payload = {
        "code": "OLD_NEWCOMER",
        "name": "旧新人低价包",
        "kind": "PACK",
        "amount_minor": 190,
        "original_minor": 1990,
        "interview_credits": {"TEXT": 3, "VOICE": 2, "VIDEO": 1},
        "validity_days": 30,
        "reason": "模拟现行老商品",
    }
    draft = data(client.post("/api/v1/admin/products", headers=admin_headers, json=old_payload))
    data(
        client.post(
            f"/api/v1/admin/products/{draft['id']}/publish",
            headers=admin_headers,
            json={"reason": "发布老商品"},
        )
    )
    old_order = data(
        client.post(
            "/api/v1/billing/orders",
            headers={**headers, "Idempotency-Key": "before-rollout"},
            json={"product_code": "OLD_NEWCOMER"},
        )
    )
    rt = client.app.state.runtime
    with rt.db.session() as db:
        first = rollout_catalog(rt, db)
        assert len(first["created"]) == 6 and first["retired_ids"] == [draft["id"]]
        assert db.get(Product, draft["id"]).status == "RETIRED"
        assert db.get(User, uid).credits == 3
        assert db.get(Order, old_order["id"]).amount_minor == 190
        audit_count = db.scalar(select(func.count()).select_from(AdminAudit))
    with rt.db.session() as db:
        second = rollout_catalog(rt, db)
        assert second["created"] == [] and second["retired_ids"] == [] and not second["invitation_changed"]
        assert db.scalar(select(func.count()).select_from(AdminAudit)) == audit_count
    denied = client.post(
        "/api/v1/billing/orders",
        headers={**headers, "Idempotency-Key": "old-again"},
        json={"product_code": "OLD_NEWCOMER"},
    )
    assert denied.status_code == 404
    paid = data(
        client.post(
            f"/api/v1/billing/orders/{old_order['id']}/dev-pay",
            headers={**headers, "Idempotency-Key": "pay-existing"},
        )
    )
    assert paid["amount_minor"] == 190 and paid["interview_credits"] == old_payload["interview_credits"]


def test_unready_cloud_defers_newcomer_offer_then_publishes_the_same_reviewed_draft(client):
    admin_login(client)
    rt = client.app.state.runtime
    with rt.db.session() as db:
        first = rollout_catalog(rt, db, publish_new_user_offers=False)
        assert {p["code"] for p in first["created"]} == {"SINGLE", "PACK_10", "MONTHLY", "VIP_MONTHLY"}
        assert len(first["deferred"]) == 2
        drafts = {r["code"]: r for r in first["deferred"]}
        assert set(drafts) == {"STARTER_TRIAL", "STARTER"}
        assert all(r["status"] == "DRAFT" and r["new_user_only"] for r in drafts.values())
        again = rollout_catalog(rt, db, publish_new_user_offers=False)
        assert not again["created"] and {r["id"] for r in again["deferred"]} == {r["id"] for r in drafts.values()}
        assert db.scalar(select(func.count()).select_from(Product)) == 6
    with rt.db.session() as db:
        enabled = rollout_catalog(rt, db, publish_new_user_offers=True)
        assert len(enabled["created"]) == 2 and {r["id"] for r in enabled["created"]} == {r["id"] for r in drafts.values()}
        assert not enabled["deferred"]
        assert db.scalar(select(func.count()).select_from(Product)) == 6


@pytest.mark.parametrize("mode", ["TEXT", "VOICE", "VIDEO"])
def test_universal_topup_can_be_used_in_any_mode_once(client, mode):
    headers, uid = login(client)
    with client.app.state.runtime.db.session() as db:
        db.get(User, uid).credits = 0
    order = data(
        client.post(
            "/api/v1/billing/orders",
            headers={**headers, "Idempotency-Key": "single"},
            json={"product_code": "SINGLE"},
        )
    )
    for key in ("pay", "repeat-pay"):
        data(
            client.post(
                f"/api/v1/billing/orders/{order['id']}/dev-pay", headers={**headers, "Idempotency-Key": key}
            )
        )
    row = interview(client, headers, config={"mode": mode})
    balance = data(client.get("/api/v1/billing/entitlements", headers=headers))
    assert balance["universal_interviews"] == 0 and balance["reserved_by_mode"][mode] == 1
    data(
        client.post(
            f"/api/v1/interviews/{row['id']}/cancel", headers={**headers, "Idempotency-Key": "cancel"}
        )
    )
    assert data(client.get("/api/v1/billing/entitlements", headers=headers))["universal_interviews"] == 1
