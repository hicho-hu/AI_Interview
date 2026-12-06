"""Publish an initial configurable VIP SKU without changing existing products."""

import argparse

from sqlalchemy import select

from app.core.errors import require
from app.db.admin_models import AdminUser, Product
from app.modules.admin.service import AdminService
from app.modules.billing.catalog import DEFAULT_PRODUCTS
from app.runtime import Runtime
from app.schemas.admin import ProductInput


def setup_vip_product(rt, db, amount_minor=2990, days=30):
    existing = db.scalar(
        select(Product).where(Product.code == "VIP_MONTHLY").order_by(Product.version.desc()).limit(1)
    )
    if existing:
        return {"id": existing.id, "code": existing.code, "status": existing.status, "created": False}
    admin = db.scalar(
        select(AdminUser)
        .where(AdminUser.role == "SUPER_ADMIN", AdminUser.status == "ACTIVE")
        .order_by(AdminUser.created_at)
        .limit(1)
    )
    require(admin, "ADMIN_REQUIRED", "请先初始化超级管理员", 409)
    service = AdminService(rt, db, admin)
    payload = ProductInput(
        code="VIP_MONTHLY",
        name="真题VIP月卡",
        kind="MONTH",
        amount_minor=amount_minor,
        original_minor=amount_minor,
        credits=0,
        interview_credits={"TEXT": 0, "VOICE": 0, "VIDEO": 0},
        vip_days=days,
        validity_days=days,
        description="VIP有效期内解锁全部已发布大厂真题，支持AI追问与单题多维复盘。",
        reason="初始化用户请求的VIP开通商品；价格和天数可由管台调整",
    )
    product = service.product(payload)
    result = service.publish(product["id"], "开通用户可购买的VIP月卡，保留现有训练套餐")
    return {
        **{key: result[key] for key in ("id", "code", "status", "vip_days", "amount_minor")},
        "created": True,
    }


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--amount-minor", type=int, default=DEFAULT_PRODUCTS["VIP_MONTHLY"]["amount_minor"])
    parser.add_argument("--days", type=int, default=30)
    args = parser.parse_args()
    rt = Runtime()
    try:
        with rt.db.session() as db:
            print(setup_vip_product(rt, db, args.amount_minor, args.days))
    finally:
        rt.db.engine.dispose()


if __name__ == "__main__":
    main()
