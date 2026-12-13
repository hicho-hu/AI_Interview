from datetime import timedelta

from sqlalchemy import select

from app.core.errors import require
from app.core.security import utcnow
from app.db.growth_models import UserAccount
from app.db.models import MediaAsset, User
from app.db.repository import owned
from app.modules.billing.service import BillingService
from app.modules.shared import Service


class AccountService(Service):
    def account(self, uid=None, lock=False):
        statement = (
            select(UserAccount)
            .where(UserAccount.user_id == (uid or self.uid))
            .execution_options(populate_existing=True)
        )
        return self.db.scalar(statement.with_for_update() if lock else statement)

    def avatar(self, asset_id=None, system_avatar_key=None):
        BillingService(self.rt, self.db, self.uid).lock_user()
        asset = None
        if asset_id:
            from app.modules.media.service import aware

            asset = owned(self.db, MediaAsset, asset_id, self.uid)
            require(
                asset.media_type == "AVATAR"
                and asset.status == "READY"
                and not asset.deleted_at
                and aware(asset.expires_at) > utcnow(),
                "AVATAR_NOT_READY",
                "请上传并确认有效头像后再保存",
                409,
            )
        else:
            require(
                system_avatar_key in {f"avatar-{index:02d}" for index in range(1, 17)},
                "AVATAR_INVALID",
                "系统头像不存在",
                422,
            )
        account = self.account(lock=True)
        if not account:
            account = UserAccount(user_id=self.uid, auth_version=0)
            self.db.add(account)
        previous_avatar = account.avatar_asset_id
        account.avatar_asset_id = asset.id if asset else None
        account.system_avatar_key = system_avatar_key if not asset else None
        if asset:
            asset.expires_at = utcnow() + timedelta(days=3650)
        self.db.flush()
        if previous_avatar and previous_avatar != (asset.id if asset else None):
            from app.modules.media.service import MediaService

            MediaService(self.rt, self.db, self.uid).delete(previous_avatar)
        self.audit("AVATAR_UPDATED", self.uid)
        from app.modules.identity.service import IdentityService

        return IdentityService(self.rt, self.db, self.uid).view(self.db.get(User, self.uid))

    def contact(self, phone):
        BillingService(self.rt, self.db, self.uid).lock_user()
        account = self.account(lock=True)
        if not account:
            account = UserAccount(user_id=self.uid, auth_version=0)
            self.db.add(account)
        account.phone_encrypted = self.rt.security.encrypt(phone) if phone else None
        self.db.flush()
        self.audit("CONTACT_UPDATED", self.uid)
        from app.modules.identity.service import IdentityService

        return IdentityService(self.rt, self.db, self.uid).view(self.db.get(User, self.uid))
