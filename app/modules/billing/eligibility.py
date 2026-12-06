"""Account-scoped newcomer eligibility, checked again at settlement under the user lock."""

from datetime import timedelta, timezone

from sqlalchemy import select

from app.core.errors import require
from app.core.security import utcnow
from app.db import product_repository as repo
from app.db.admin_models import OrderSnapshot, Product


def eligibility(user, policy, paid, now=None):
    if not policy.get("new_user_only", False):
        return {"can_purchase": True, "purchase_restriction": None}
    days = int(policy.get("new_user_window_days", 7))
    reason = None
    if paid:
        reason = "新手礼包仅限从未成功支付的用户购买，退款后不恢复资格"
    elif (now or utcnow()) >= (
        user.created_at if user.created_at.tzinfo else user.created_at.replace(tzinfo=timezone.utc)
    ) + timedelta(days=days):
        reason = f"新手礼包仅限注册{days}天内购买，你已超过新手期限"
    return {"can_purchase": reason is None, "purchase_restriction": reason}


def enforce(db, user, policy):
    if policy.get("new_user_only", False):
        result = eligibility(user, policy, repo.has_paid(db, user.id))
        require(result["can_purchase"], "BILLING_NEW_USER_ONLY", result["purchase_restriction"], 403)


def order_policy(db, order):
    snapshot = db.scalar(select(OrderSnapshot).where(OrderSnapshot.order_id == order.id))
    values = snapshot.snapshot_json if snapshot else {}
    if "new_user_only" in values:
        return values
    # Pre-fix pending newcomer orders must also pass eligibility before a first payment.
    product = db.get(Product, snapshot.product_id) if snapshot and snapshot.product_id else None
    if product:
        return {
            **values,
            "new_user_only": product.new_user_only,
            "new_user_window_days": product.new_user_window_days,
        }
    legacy_newcomer = order.product_code == "T_3" or (
        order.product_code == "STARTER" and int(values.get("vip_days", 0)) == 7
    )
    return {**values, "new_user_only": legacy_newcomer, "new_user_window_days": 7}
