"""Replace the sale catalog through versioned admin publishing, preserving order snapshots."""

from app.core.errors import require
from app.db import product_repository as repo
from app.modules.admin.service import AdminService
from app.modules.billing.catalog import CATALOG_RELEASE, product_inputs
from app.modules.growth.service import GrowthService
from app.schemas.growth import InvitationConfigInput


def rollout_catalog(runtime, db, admin_id=None, publish_new_user_offers=True):
    admin = repo.operator(db, admin_id)
    require(admin, "ADMIN_REQUIRED", "请先初始化启用的超级管理员，再发布权益套餐", 409)
    service = AdminService(runtime, db, admin)
    rows = repo.locked_catalog(db)
    plans = product_inputs()
    planned = {plan.code for plan in plans}
    created, retired, deferred = [], [], []
    for plan in plans:
        active = next(
            (row for row in reversed(rows) if row.code == plan.code and row.status == "PUBLISHED"), None
        )
        expected = plan.model_dump(exclude={"reason"})
        draft = next(
            (
                row
                for row in reversed(rows)
                if row.code == plan.code
                and row.status == "DRAFT"
                and all(getattr(row, key) == value for key, value in expected.items())
            ),
            None,
        )
        if plan.new_user_only and not publish_new_user_offers:
            if active:
                service.offline(active.id, "主网尚未部署首单资格校验，暂缓新手优惠上架")
                retired.append(active.id)
            if draft:
                from app.db.admin_repository import fields
                from app.modules.admin.service import PRODUCT_FIELDS

                deferred.append(fields(draft, PRODUCT_FIELDS))
            else:
                deferred.append(service.product(plan))
            continue
        if active and all(getattr(active, key) == value for key, value in expected.items()):
            continue
        draft_id = draft.id if draft else service.product(plan)["id"]
        created.append(service.publish(draft_id, f"{CATALOG_RELEASE} 替换当前权益组合"))
    for row in rows:
        if row.code not in planned and row.status == "PUBLISHED":
            service.offline(row.id, f"{CATALOG_RELEASE} 统一套餐梯度，旧版本及已购权益保留")
            retired.append(row.id)
    growth = GrowthService(runtime, db)
    before_invitation = growth.config()
    invitation = InvitationConfigInput(
        threshold=1,
        inviter_rewards={"TEXT": 1},
        invitee_rewards={"TEXT": 1},
        reason=f"{CATALOG_RELEASE} 每邀请1名完成账号验证注册的新人，双方各得1次文字面试",
    )
    desired = invitation.model_dump(exclude={"reason"})
    invitation_changed = before_invitation.get("id") is None or any(
        before_invitation.get(key) != value for key, value in desired.items()
    )
    if invitation_changed:
        growth.configure(invitation, admin.id)
        service.audit("INVITATION_CONFIG_UPDATED", "invitation", invitation.reason)
    return {
        "release": CATALOG_RELEASE,
        "admin_id": admin.id,
        "created": created,
        "retired_ids": retired,
        "deferred": deferred,
        "invitation_changed": invitation_changed,
        "before_invitation": before_invitation,
        "invitation": growth.config(),
    }
