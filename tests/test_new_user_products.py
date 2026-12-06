from concurrent.futures import ThreadPoolExecutor
from datetime import timedelta
from pathlib import Path
from types import SimpleNamespace

from alembic.config import Config
from sqlalchemy import func, inspect, select

from alembic import command
from app.core.errors import BusinessError
from app.core.security import utcnow
from app.db.admin_models import OrderSnapshot, Product
from app.db.models import Order, Usage, User
from app.modules.billing.catalog import DEFAULT_PRODUCTS
from app.modules.billing.eligibility import eligibility
from app.modules.billing.service import BillingService
from scripts.export_schema_sql import render_product_eligibility_sql
from tests.conftest import data, login
from tests.test_admin import admin_login


def create(client, headers, code="STARTER", key="create"):
    return data(
        client.post(
            "/api/v1/billing/orders", headers={**headers, "Idempotency-Key": key}, json={"product_code": code}
        )
    )


def pay(client, headers, order, key="pay"):
    return client.post(
        f"/api/v1/billing/orders/{order['id']}/dev-pay", headers={**headers, "Idempotency-Key": key}
    )


def test_newcomer_order_is_reused_and_first_payment_is_granted_once(client):
    headers, uid = login(client)
    first = create(client, headers)
    assert first["new_user_only"] and first["new_user_window_days"] == 7
    assert create(client, headers, key="another-key")["id"] == first["id"]
    assert data(pay(client, headers, first))["status"] == "PAID"
    with client.app.state.runtime.db.session() as db:
        db.get(User, uid).created_at = utcnow() - timedelta(days=30)
    assert data(pay(client, headers, first, "duplicate-after-window"))["status"] == "PAID"
    assert (
        client.post(
            "/api/v1/billing/orders",
            headers={**headers, "Idempotency-Key": "again"},
            json={"product_code": "STARTER"},
        ).status_code
        == 403
    )
    item = next(
        r
        for r in data(client.get("/api/v1/billing/products", headers=headers))["items"]
        if r["code"] == "STARTER"
    )
    assert not item["can_purchase"] and "退款" in item["purchase_restriction"]
    with client.app.state.runtime.db.session() as db:
        assert db.scalar(select(func.count()).select_from(Order)) == 1
        assert db.scalar(select(func.count()).select_from(Usage).where(Usage.usage_type == "PURCHASE")) == 1


def test_old_registration_is_denied_but_regular_products_remain_available(client):
    headers, uid = login(client)
    with client.app.state.runtime.db.session() as db:
        db.get(User, uid).created_at = utcnow() - timedelta(days=8)
    response = client.post(
        "/api/v1/billing/orders",
        headers={**headers, "Idempotency-Key": "old"},
        json={"product_code": "STARTER"},
    )
    assert response.status_code == 403 and response.json()["code"] == "BILLING_NEW_USER_ONLY"
    assert data(pay(client, headers, create(client, headers, "SINGLE")))["status"] == "PAID"


def test_any_successful_purchase_and_refund_prevent_newcomer_discount(client):
    headers, _ = login(client)
    order = create(client, headers, "SINGLE")
    data(pay(client, headers, order))
    data(
        client.post(
            f"/api/v1/billing/orders/{order['id']}/refund", headers={**headers, "Idempotency-Key": "refund"}
        )
    )
    denied = client.post(
        "/api/v1/billing/orders",
        headers={**headers, "Idempotency-Key": "newcomer-after-refund"},
        json={"product_code": "STARTER"},
    )
    assert denied.status_code == 403


def test_payment_rechecks_age_and_other_purchase_after_order_creation(client):
    headers, uid = login(client)
    pending = create(client, headers)
    with client.app.state.runtime.db.session() as db:
        db.get(User, uid).created_at = utcnow() - timedelta(days=8)
    assert pay(client, headers, pending).status_code == 403
    with client.app.state.runtime.db.session() as db:
        assert db.get(Order, pending["id"]).status == "PENDING"
        assert db.get(User, uid).credits == 3
        db.get(User, uid).created_at = utcnow()
    regular = create(client, headers, "SINGLE", "regular-first")
    data(pay(client, headers, regular, "regular-pay"))
    assert pay(client, headers, pending, "pay-old-newcomer").status_code == 403


def test_concurrent_newcomer_settlements_of_legacy_orders_cannot_both_succeed(client):
    headers, uid = login(client)
    rt = client.app.state.runtime
    ids = []
    with rt.db.session() as db:
        db.get(User, uid).credits = 0
        for _ in range(2):
            order = Order(user_id=uid, product_code="STARTER", amount_minor=1990, credits=3, currency="CNY")
            db.add(order)
            db.flush()
            db.add(
                OrderSnapshot(
                    order_id=order.id, snapshot_json={**DEFAULT_PRODUCTS["STARTER"], "code": "STARTER"}
                )
            )
            ids.append(order.id)

    def settle(oid):
        try:
            with rt.db.session() as db:
                return BillingService(rt, db, uid).pay(oid, "concurrent-" + oid)
        except BusinessError as error:
            return error.code

    with ThreadPoolExecutor(max_workers=2) as executor:
        results = list(executor.map(settle, ids))
    assert sum(isinstance(r, dict) for r in results) == 1
    assert results.count("BILLING_NEW_USER_ONLY") == 1
    with rt.db.session() as db:
        assert db.scalar(select(func.count()).select_from(Order).where(Order.status == "PAID")) == 1
    balance = data(client.get("/api/v1/billing/entitlements", headers=headers))
    assert balance["interview_credits"] == {"TEXT": 1, "VOICE": 1, "VIDEO": 1}


def test_concurrent_checkout_keys_reuse_one_pending_newcomer_order(client):
    _, uid = login(client)
    rt = client.app.state.runtime
    from app.schemas.contracts import OrderInput

    def checkout(index):
        with rt.db.session() as db:
            return BillingService(rt, db, uid).order(OrderInput(product_code="STARTER"), f"checkout-{index}")[
                "id"
            ]

    with ThreadPoolExecutor(max_workers=3) as executor:
        ids = list(executor.map(checkout, range(3)))
    assert len(set(ids)) == 1


def test_registration_window_has_exact_utc_boundary():
    start = utcnow()
    user = SimpleNamespace(created_at=start)
    policy = {"new_user_only": True, "new_user_window_days": 7}
    assert eligibility(user, policy, False, start + timedelta(days=7, microseconds=-1))["can_purchase"]
    assert not eligibility(user, policy, False, start + timedelta(days=7))["can_purchase"]


def test_legacy_admin_payload_cannot_accidentally_remove_newcomer_policy(client):
    from app.db.admin_models import AdminUser
    from app.modules.admin.service import AdminService
    from app.schemas.admin import ProductInput

    _, aid = admin_login(client)
    rt = client.app.state.runtime
    base = dict(
        code="CUSTOM_NEWCOMER",
        name="不限名称的首单优惠",
        kind="PACK",
        amount_minor=100,
        original_minor=100,
        credits=1,
        validity_days=30,
        reason="验证旧管台字段兼容",
    )
    with rt.db.session() as db:
        service = AdminService(rt, db, db.get(AdminUser, aid))
        first = service.product(ProductInput(**base, new_user_only=True, new_user_window_days=2))
        service.publish(first["id"], "发布两天首单优惠")
        old_client = service.product(ProductInput(**base))
        assert old_client["new_user_only"] and old_client["new_user_window_days"] == 2
        edited = service.update_product(old_client["id"], ProductInput(**base))
        assert edited["new_user_only"] and edited["new_user_window_days"] == 2
        explicit = service.update_product(old_client["id"], ProductInput(**base, new_user_only=False))
        assert not explicit["new_user_only"]


def test_historical_regular_starter_order_is_not_reclassified_as_a_newcomer_offer(client):
    headers, uid = login(client)
    data(pay(client, headers, create(client, headers, "SINGLE")))
    with client.app.state.runtime.db.session() as db:
        db.get(User, uid).created_at = utcnow() - timedelta(days=30)
        order = Order(user_id=uid, product_code="STARTER", amount_minor=3990, credits=6, currency="CNY")
        db.add(order)
        db.flush()
        db.add(
            OrderSnapshot(
                order_id=order.id,
                snapshot_json={
                    "name": "旧多模式体验套餐",
                    "vip_days": 0,
                    "interview_credits": {"TEXT": 3, "VOICE": 2, "VIDEO": 1},
                },
            )
        )
        oid = order.id
    response = client.post(
        f"/api/v1/billing/orders/{oid}/dev-pay", headers={**headers, "Idempotency-Key": "old-regular"}
    )
    assert response.status_code == 200 and response.json()["data"]["amount_minor"] == 3990


def test_migration_closes_legacy_newcomer_pending_order_and_roundtrips(client):
    headers, uid = login(client)
    root, aid = admin_login(client)
    rt = client.app.state.runtime
    data(pay(client, headers, create(client, headers, "SINGLE")))
    with rt.db.session() as db:
        product = Product(
            code="T_3",
            version=1,
            name="历史新人专享包",
            kind="PACK",
            amount_minor=190,
            original_minor=190,
            credits=6,
            validity_days=30,
            currency="CNY",
            description="历史待支付优惠",
            status="PUBLISHED",
            created_by=aid,
        )
        db.add(product)
        db.flush()
        order = Order(user_id=uid, product_code="T_3", amount_minor=190, credits=6, currency="CNY")
        db.add(order)
        db.flush()
        db.add(
            OrderSnapshot(
                order_id=order.id, product_id=product.id, snapshot_json={"credits": 6, "vip_days": 0}
            )
        )
        oid, pid = order.id, product.id
    config = Config("alembic.ini")
    config.attributes["database_url"] = rt.settings.database_url
    command.downgrade(config, "m2b6d4e58a71")
    assert "new_user_only" not in {c["name"] for c in inspect(rt.db.engine).get_columns("product_skus")}
    command.upgrade(config, "head")
    command.check(config)
    with rt.db.session() as db:
        assert db.get(Product, pid).new_user_only
    assert (
        client.post(
            f"/api/v1/billing/orders/{oid}/dev-pay", headers={**headers, "Idempotency-Key": "legacy-gift"}
        ).status_code
        == 403
    )
    sql = render_product_eligibility_sql()
    assert Path("docs/sql/update_20261206_product_eligibility_mysql.sql").read_text() == sql
