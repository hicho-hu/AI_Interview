import os
from datetime import timedelta
from pathlib import Path

import pytest
from sqlalchemy import func, select

from app.core.errors import BusinessError
from app.core.security import utcnow
from app.db.admin_models import AdminAudit, Product
from app.db.models import Usage, User
from app.modules.billing.trial_catalog import TRIAL_CODE, ensure_trial
from scripts.export_starter_trial_sql import render_trial_sql
from tests.conftest import data, login
from tests.test_admin import admin_login
from tests.test_initial_data_sql import import_sql
from tests.test_new_user_products import create, pay


def test_trial_payments_grant_exact_entitlements_once_and_share_first_order_qualification(client):
    headers, uid = login(client, "starter-trial-buyer")
    trial = create(client, headers, TRIAL_CODE, "trial")
    starter = create(client, headers, "STARTER", "starter-pending")
    assert trial["amount_minor"] == 990 and trial["vip_days"] == 1 and trial["new_user_only"]
    assert trial["interview_credits"] == {"TEXT": 1, "VOICE": 1, "VIDEO": 1}
    data(pay(client, headers, trial, "pay-trial"))
    data(pay(client, headers, trial, "pay-trial-retry"))
    entitlements = data(client.get("/api/v1/billing/entitlements", headers=headers))
    assert entitlements["interview_credits"] == {"TEXT": 1, "VOICE": 1, "VIDEO": 1}
    assert entitlements["universal_interviews"] == 3
    user = data(client.get("/api/v1/users/me", headers=headers))
    assert user["membership"]["active"]
    from datetime import datetime

    assert timedelta(hours=23) < datetime.fromisoformat(user["membership"]["expires_at"]) - utcnow() <= timedelta(days=1)
    assert pay(client, headers, starter, "second-newcomer-offer").status_code == 403
    data(client.post(f"/api/v1/billing/orders/{trial['id']}/refund", headers={**headers, "Idempotency-Key": "refund-trial"}))
    assert client.post("/api/v1/billing/orders", headers={**headers, "Idempotency-Key": "after-refund"}, json={"product_code": TRIAL_CODE}).status_code == 403
    with client.app.state.runtime.db.session() as db:
        assert db.scalar(select(func.count()).select_from(Usage).where(Usage.user_id == uid, Usage.usage_type == "PURCHASE")) == 1


def test_trial_is_not_available_to_old_or_previously_paying_users(client):
    headers, uid = login(client, "trial-age-window")
    with client.app.state.runtime.db.session() as db:
        db.get(User, uid).created_at = utcnow() - timedelta(days=8)
    denied = client.post("/api/v1/billing/orders", headers={**headers, "Idempotency-Key": "expired-window"}, json={"product_code": TRIAL_CODE})
    assert denied.status_code == 403
    products = data(client.get("/api/v1/billing/products", headers=headers))["items"]
    assert not next(p for p in products if p["code"] == TRIAL_CODE)["can_purchase"]


def test_trial_publisher_only_adds_requested_sku_and_preserves_operator_edits(client):
    _, aid = admin_login(client)
    runtime = client.app.state.runtime
    with runtime.db.session() as db:
        custom = Product(code="KEEP_CUSTOM", version=1, name="现有运营套餐", kind="PACK", amount_minor=1500,
                         original_minor=1500, credits=2, validity_days=30, description="现有运营配置，发布体验包时必须保留", status="PUBLISHED", created_by=aid)
        db.add(custom)
        db.flush()
        identity = custom.id
        result = ensure_trial(runtime, db)
        assert result["created"] and result["status"] == "PUBLISHED" and result["amount_minor"] == 990
        assert custom.status == "PUBLISHED" and custom.amount_minor == 1500
    with runtime.db.session() as db:
        before = db.scalar(select(func.count()).select_from(AdminAudit))
        repeated = ensure_trial(runtime, db)
        assert not repeated["created"] and repeated["id"] == result["id"]
        assert db.scalar(select(func.count()).select_from(AdminAudit)) == before
        assert db.get(Product, identity).status == "PUBLISHED"
        db.get(Product, result["id"]).amount_minor = 1200
    with runtime.db.session() as db:
        with pytest.raises(BusinessError, match="体验包已有其他配置"):
            ensure_trial(runtime, db)
        assert db.get(Product, result["id"]).amount_minor == 1200


def test_trial_sql_export_is_additive_and_reproducible():
    sql = render_trial_sql()
    assert sql == Path("docs/sql/update_20261213_starter_trial_mysql.sql").read_text()
    assert "STARTER_TRIAL" in sql and "JSON_OBJECT('TEXT', 1, 'VOICE', 1, 'VIDEO', 1)" in sql
    assert "UPDATE " not in sql and "ALTER TABLE" not in sql and "DELETE " not in sql


@pytest.mark.skipif(not os.environ.get("TEST_DATABASE_URL"), reason="requires MySQL test server")
def test_mysql_portable_trial_sql_uses_target_admin_and_is_idempotent(client):
    _, aid = admin_login(client)
    first = import_sql(client.app.state.runtime.settings, render_trial_sql())
    assert first[-1][0][0] == "CREATED"
    repeated = import_sql(client.app.state.runtime.settings, render_trial_sql())
    assert repeated[-1][0][0] == "EXISTING_SKU_PRESERVED"
    with client.app.state.runtime.db.session() as db:
        rows = db.scalars(select(Product).where(Product.code == TRIAL_CODE)).all()
        assert len(rows) == 1 and rows[0].created_by == aid and rows[0].status == "PUBLISHED"
        assert rows[0].new_user_only and rows[0].vip_days == 1 and rows[0].amount_minor == 990
