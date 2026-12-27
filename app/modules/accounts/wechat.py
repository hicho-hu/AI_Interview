"""Explicitly bind the current mini-program WeChat identity to the signed-in owner."""

from app.core.errors import require
from app.db import sms_repository as phones
from app.db import wechat_repository as repo
from app.modules.identity.service import IdentityService
from app.modules.shared import Service
from app.providers.wechat import WeChatProvider


class WeChatBindingService(Service):
    def bind(self, code, key):
        user = phones.user(self.db, self.uid)
        require(user and user.status == "ACTIVE", "AUTH_UNAUTHORIZED", "账号不可用", 401)
        account = phones.user_account(self.db, self.uid)
        require(account and account.login_phone_hash and account.phone_verified_at,
                "PHONE_NOT_BOUND", "请先绑定并验证登录手机号，再绑定微信", 409)
        IdentityService(self.rt, self.db, self.uid).require_consents("PRIVACY", "TERMS")

        def operation():
            require(self.rt.cache.hit(f"wechat-bind:{self.uid}", 6),
                    "RATE_LIMITED", "微信绑定操作过于频繁，请稍后重试", 429)
            openid = WeChatProvider(self.rt.settings).exchange(code)
            digest = self.rt.security.identity_hash
            identity = repo.identity_for_subject(self.db,
                digest("wechat-mini:" + self.rt.settings.wechat_app_id + ":" + openid),
                self.rt.settings.wechat_app_id, digest("wechat:" + openid))
            # Match the phone-registration lock order: identity, then owner.
            current = phones.user(self.db, self.uid, lock=True)
            require(current and current.status == "ACTIVE", "AUTH_UNAUTHORIZED", "账号不可用", 401)
            require(identity.user_id in (None, self.uid), "WECHAT_ALREADY_BOUND",
                    "此微信已绑定其他账号，请使用微信快捷登录进入原账号", 409)
            require(identity.user_id == self.uid or repo.bind_owner(self.db, identity.id, self.uid), "WECHAT_ALREADY_BOUND",
                    "此微信已绑定其他账号，请使用微信快捷登录进入原账号", 409)
            self.audit("WECHAT_ACCOUNT_BOUND", identity.id)
            return IdentityService(self.rt, self.db, self.uid).view(current)

        # The generic business idempotency table records no raw code or openid.
        return self.idem("account:wechat-binding", key, {"code": code}, operation)
