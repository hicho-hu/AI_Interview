"""Link a new WeChat identity only after phone ownership is verified."""

import json
import secrets
from datetime import timedelta

from sqlalchemy.exc import IntegrityError

from app.core.errors import BusinessError, require
from app.core.security import utcnow
from app.db import sms_repository as phones
from app.db import wechat_repository as repo
from app.db.wechat_models import WeChatLoginRequest
from app.modules.accounts.phone import PhoneAccountService
from app.modules.identity.service import IdentityService
from app.modules.shared import Service, dump
from app.providers.wechat import WeChatProvider
from app.schemas.sms import PublicSMSCode


class WeChatIdentityService:
    def __init__(self, runtime):
        self.rt = runtime

    def digest(self, value):
        return self.rt.security.identity_hash(value)

    def cached(self, db, row, fingerprint):
        require(row.request_hash == fingerprint, "IDEMPOTENCY_CONFLICT", "幂等键已用于其他微信登录请求", 409)
        require(row.expires_at > utcnow(), "AUTH_WECHAT_EXPIRED", "微信登录凭证已过期，请重新授权", 401)
        require(row.status != "EXCHANGING", "AUTH_WECHAT_PROCESSING", "微信登录正在确认，请稍后重试", 409)
        if row.status == "FAILED":
            code = row.error_code or "AUTH_PROVIDER_UNAVAILABLE"
            status = 403 if code == "AUTH_ACCOUNT_DISABLED" else 401 if code == "AUTH_WECHAT_REJECTED" else 503
            raise BusinessError(code, "微信登录未完成，请重新授权", status)
        require(row.result_encrypted, "AUTH_WECHAT_EXPIRED", "请重新进行微信登录", 401)
        result = json.loads(self.rt.security.decrypt(row.result_encrypted))
        if result.get("access_token"):
            user, _ = IdentityService(self.rt, db).authenticate(result["access_token"])
            require(user.status == "ACTIVE", "AUTH_ACCOUNT_DISABLED", "账号不可用", 403)
        else:
            result["expires_in"] = max(0, int((row.expires_at - utcnow()).total_seconds()))
        return result

    def login(self, code, nickname="面试练习者", key=None, ip="local"):
        fingerprint = self.digest(dump({"code": code, "nickname": nickname}))
        key_hash = self.digest("wechat-login:" + (key or self.digest(code)))
        ip_hash = self.digest("wechat-login-ip:" + ip)
        with self.rt.db.session() as db:
            previous = repo.request_by(db, lock=True, request_key_hash=key_hash)
            if previous:
                return self.cached(db, previous, fingerprint)
            require(repo.attempts(db, ip_hash, utcnow() - timedelta(minutes=1)) < 10,
                    "RATE_LIMITED", "微信登录过于频繁，请稍后再试", 429)
            try:
                with db.begin_nested():
                    row = WeChatLoginRequest(request_key_hash=key_hash, request_hash=fingerprint,
                        ip_hash=ip_hash, status="EXCHANGING", expires_at=utcnow() + timedelta(minutes=10))
                    db.add(row)
                    db.flush()
                request_id = row.id
            except IntegrityError:
                return self.cached(db, repo.request_by(db, lock=True, request_key_hash=key_hash), fingerprint)
        # Reserve durably before exchanging a single-use code; never automatically resend it.
        try:
            openid = WeChatProvider(self.rt.settings).exchange(code)
            return self.complete_login(request_id, openid)
        except BusinessError as error:
            with self.rt.db.session() as db:
                row = repo.request_by(db, lock=True, id=request_id)
                row.status, row.error_code = "FAILED", error.code
            raise

    def complete_login(self, request_id, openid):
        with self.rt.db.session() as db:
            row = repo.request_by(db, lock=True, id=request_id)
            binding = repo.identity_for_subject(db,
                self.digest("wechat-mini:" + self.rt.settings.wechat_app_id + ":" + openid),
                self.rt.settings.wechat_app_id, self.digest("wechat:" + openid))
            row.identity_id = binding.id
            if binding.user_id:
                user = phones.user(db, binding.user_id)
                require(user and user.status == "ACTIVE", "AUTH_ACCOUNT_DISABLED", "账号不可用", 403)
                result = PhoneAccountService(self.rt)._result(db, user)
                row.status, row.completed_at = "AUTHENTICATED", utcnow()
            else:
                ticket = secrets.token_urlsafe(48)
                row.ticket_hash, row.status = self.digest("wechat-ticket:" + ticket), "PHONE_REQUIRED"
                result = {"requires_phone_registration": True, "registration_ticket": ticket,
                    "expires_in": max(0, int((row.expires_at - utcnow()).total_seconds())),
                    "message": "请验证手机号完成注册，与Web端共用账号和权益"}
            row.result_encrypted = self.rt.security.encrypt(dump(result))
            return result

    def pending(self, db, ticket, lock=False, allow_completed=False):
        row = repo.request_by(db, lock=lock, ticket_hash=self.digest("wechat-ticket:" + ticket))
        states = ("PHONE_REQUIRED", "COMPLETED") if allow_completed else ("PHONE_REQUIRED",)
        require(row and row.status in states and row.expires_at > utcnow(),
                "AUTH_WECHAT_EXPIRED", "微信注册凭证已过期或已使用，请重新微信登录", 401)
        return row

    def context(self, row):
        return self.digest("wechat-phone-context:" + row.id)

    def send_phone_code(self, data, key, ip):
        with self.rt.db.session() as db:
            row = self.pending(db, data.registration_ticket)
            require(row.expires_at > utcnow() + timedelta(seconds=60),
                    "AUTH_WECHAT_EXPIRED", "微信注册凭证即将过期，请重新微信登录", 401)
            binding = repo.identity(db, row.identity_id)
            service = PhoneAccountService(self.rt, context_hash=self.context(row))
            account = phones.phone_account(db, service.phone_hash(data.phone))
            require(not binding.user_id or (account and binding.user_id == account.user_id),
                    "WECHAT_ALREADY_BOUND", "微信已关联其他账号，请重新微信登录", 409)
            purpose = "LOGIN" if account else "REGISTER"
        result = service.send_code(PublicSMSCode(phone=data.phone, purpose=purpose, agreed=True), key, ip)
        return {**result, "purpose": purpose}

    def register(self, data, key):
        require(data.policy_version == self.rt.settings.policy_version,
                "CONSENT_VERSION_MISMATCH", "协议已更新，请阅读最新协议后重试", 409)
        with self.rt.db.session() as db:
            row = self.pending(db, data.registration_ticket, allow_completed=True)
            service = PhoneAccountService(self.rt, context_hash=self.context(row))
            challenge = phones.challenge(db, data.challenge_id)
            require(challenge and challenge.context_hash == service.context_hash
                    and challenge.purpose in ("REGISTER", "LOGIN"),
                    "SMS_CODE_INVALID", "请使用本次微信注册发送的验证码", 400)
            purpose = challenge.purpose

        def prepare(db):
            pending = self.pending(db, data.registration_ticket, lock=True, allow_completed=True)
            repo.identity(db, pending.identity_id, lock=True)

        def complete(db, _purpose, payload, digest, user, account):
            pending = self.pending(db, payload.registration_ticket, lock=True)
            binding = repo.identity(db, pending.identity_id, lock=True)
            require(not binding.user_id or (user and binding.user_id == user.id),
                    "WECHAT_ALREADY_BOUND", "微信已关联其他账号，请重新微信登录", 409)
            is_new_user = user is None
            result = service._apply(db, "LOGIN" if user else "REGISTER", payload, digest, user, account)
            result["is_new_user"] = is_new_user
            user = phones.user(db, result["user"]["id"])
            binding.user_id = user.id
            identity = IdentityService(self.rt, db, user.id)
            for kind in ("PRIVACY", "TERMS", "AI_PROCESSING"):
                identity.consent(kind, payload.policy_version)
            result["consents_recorded"] = True
            Service(self.rt, db, user.id).audit("WECHAT_PHONE_LINKED", binding.id)
            pending.status, pending.completed_at = "COMPLETED", utcnow()
            pending.result_encrypted = self.rt.security.encrypt(dump(result))
            return result

        for attempt in range(2):
            try:
                return service.consume(data, purpose, key, operation=complete, prepare=prepare)
            except IntegrityError:
                if attempt:
                    raise BusinessError("AUTH_REGISTRATION_CONFLICT", "账号注册状态已更新，请重试", 409) from None
            except BusinessError as error:
                if error.code != "PHONE_ALREADY_REGISTERED" or attempt:
                    raise
