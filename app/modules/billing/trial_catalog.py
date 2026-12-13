"""Publish only the requested newcomer trial; retain other products and operator edits."""

from app.core.errors import require
from app.db import product_repository as repository
from app.db.admin_repository import fields
from app.modules.admin.service import PRODUCT_FIELDS, AdminService
from app.modules.billing.catalog import product_inputs

TRIAL_CODE = "STARTER_TRIAL"


def ensure_trial(runtime, db, admin_id=None):
    admin = repository.operator(db, admin_id)
    require(admin, "ADMIN_REQUIRED", "请先初始化启用的超级管理员", 409)
    plan = next(row for row in product_inputs() if row.code == TRIAL_CODE)
    existing = repository.latest(db, TRIAL_CODE)
    if existing:
        expected = plan.model_dump(exclude={"reason"})
        require(all(getattr(existing, key) == value for key, value in expected.items())
                and existing.status in ("PUBLISHED", "DRAFT"),
                "TRIAL_ALREADY_CONFIGURED", "体验包已有其他配置或已下架，请在管台确认；脚本不覆盖运营配置", 409)
        if existing.status == "PUBLISHED":
            return {**fields(existing, PRODUCT_FIELDS), "created": False}
    service = AdminService(runtime, db, admin)
    identity = existing.id if existing else service.product(plan)["id"]
    return {**service.publish(identity, "新增9.9元新手体验包：1天VIP及三种模拟面试各1次"), "created": True}
