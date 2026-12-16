"""Phone accounts: durable SMS reservations, bounded verification and atomic account changes."""

import hmac
import json
import secrets
from datetime import timedelta

from sqlalchemy import select

from app.core.errors import BusinessError, require
from app.core.security import new_id, utcnow
from app.db import sms_repository as repo
from app.db.growth_models import UserAccount
from app.db.models import RevokedToken, User
from app.db.sms_models import SMSChallenge
from app.db.user_repository import find_user
from app.modules.admin.security import password_hash, password_matches
from app.modules.billing.service import BillingService
from app.modules.identity.service import IdentityService
from app.modules.messaging.management import SMSManagementService
from app.modules.shared import Service, dump
from app.providers.sms import AliyunSMS


class PhoneAccountService:
    def __init__(self, runtime, user_id=None, context_hash=None):
        self.rt, self.uid, self.context_hash = runtime, user_id, context_hash

    def digest(self, value):
        return self.rt.security.identity_hash(value)

    def phone_hash(self, phone):
        return self.digest("login-phone:" + phone)

    @staticmethod
    def key(key):
        require(key and 1 <= len(key) <= 120, "IDEMPOTENCY_REQUIRED", "请提供1至120字符的Idempotency-Key")

    def send_view(self, row):
        if row.status == "FAILED":
            raise BusinessError(row.error_code or "SMS_UNAVAILABLE", "短信提交失败，请稍后重新获取验证码", 503)
        return {"challenge_id": row.id, "expires_in": max(0, int((row.expires_at - utcnow()).total_seconds())),
                "resend_after": max(0, 60 - int((utcnow() - row.created_at).total_seconds())),
                "delivery": "aliyun", "delivery_status": row.status,
                "message": "短信提交结果尚未确认，如已收到验证码可直接填写" if row.status in ("UNKNOWN", "SENDING") else "验证码已提交发送"}

    def send_code(self, data, key, ip="local"):
        self.key(key)
        purpose, role = data.purpose, getattr(data, "phone_role", "TARGET")
        digest, ip_hash = self.phone_hash(data.phone), self.digest("sms-ip:" + ip)
        payload = {"phone": data.phone, "purpose": purpose, "role": role, "owner": self.uid}
        if self.context_hash:
            payload["context"] = self.context_hash
        fingerprint = self.digest(dump(payload))
        # The reservation commits before touching a billed, non-idempotent provider.
        with self.rt.db.session() as db:
            manager = SMSManagementService(self.rt, db)
            manager.channel(lock=True)
            previous = repo.challenge_by_key(db, self.digest("sms-key:" + key))
            if previous:
                require(previous.request_hash == fingerprint, "IDEMPOTENCY_CONFLICT", "幂等键已用于不同短信请求", 409)
                return self.send_view(previous)
            config, delivery_settings = manager.delivery_settings(purpose)
            account = self._send_subject(db, data, digest, role)
            now = utcnow()
            for seconds, maximum, conditions in (
                (60, 1, {"phone_hash": digest}), (3600, 5, {"phone_hash": digest}),
                (86400, 10, {"phone_hash": digest}), (3600, 20, {"ip_hash": ip_hash}),
                (86400, self.rt.settings.sms_daily_limit, {}),
            ):
                require(repo.count_sends(db, now - timedelta(seconds=seconds), **conditions) < maximum,
                        "SMS_RATE_LIMITED", "验证码请求过于频繁，请稍后重试", 429)
            repo.supersede(db, digest, purpose, self.uid, role, now)
            identity, code = new_id(), f"{secrets.randbelow(1000000):06d}"
            row = SMSChallenge(id=identity, request_key_hash=self.digest("sms-key:" + key), request_hash=fingerprint,
                phone_hash=digest, phone_encrypted=self.rt.security.encrypt(data.phone), ip_hash=ip_hash,
                purpose=purpose, phone_role=role, user_id=self.uid, auth_version=account.auth_version if account else 0,
                config_id=config.id, code_hash=self.digest(f"sms-code:{identity}:{code}"), status="SENDING", attempts=0,
                expires_at=now + timedelta(seconds=config.ttl_seconds), context_hash=self.context_hash)
            db.add(row)
            db.flush()
        receipt, failure = None, None
        try:
            receipt = AliyunSMS(delivery_settings).send_code(data.phone, code, identity)
        except BusinessError as error:
            failure = error
        with self.rt.db.session() as db:
            row = repo.challenge(db, identity, lock=True)
            if row.status == "SENDING":
                if receipt:
                    row.status, row.biz_id = "SENT", receipt["biz_id"]
                else:
                    uncertain = failure.code in ("SMS_UNAVAILABLE", "SMS_RESPONSE_INVALID")
                    row.status = "UNKNOWN" if uncertain else "FAILED"
                    row.error_code = failure.code
            # Failure is returned only after committing the reservation and terminal state.
            result = None if row.status == "FAILED" else self.send_view(row)
        if result is None:
            raise failure
        return result

    def _send_subject(self, db, data, digest, role):
        account = repo.phone_account(db, digest)
        if data.purpose == "REGISTER":
            require(not account, "PHONE_ALREADY_REGISTERED", "该手机号已注册或绑定，请直接登录", 409)
            return None
        if data.purpose in ("LOGIN", "RESET_PASSWORD"):
            require(account, "PHONE_NOT_REGISTERED", "该手机号尚未注册，请先注册账号", 400)
            require(repo.user(db, account.user_id).status == "ACTIVE", "AUTH_ACCOUNT_DISABLED", "账号不可用", 403)
            return None
        require(self.uid, "AUTH_UNAUTHORIZED", "请先登录", 401)
        user = repo.user(db, self.uid, lock=True)
        require(user and user.status == "ACTIVE", "AUTH_ACCOUNT_DISABLED", "账号不可用", 403)
        owner = repo.user_account(db, self.uid, lock=True)
        if data.purpose == "BIND_PHONE":
            require(role == "TARGET" and not (owner and owner.login_phone_hash),
                    "PHONE_ALREADY_BOUND", "当前账号已有登录手机号，请使用修改手机号", 409)
            require(not account or account.user_id == self.uid, "PHONE_ALREADY_REGISTERED", "该手机号已被其他账号绑定", 409)
        else:
            require(owner and owner.login_phone_hash, "PHONE_NOT_BOUND", "请先绑定登录手机号", 409)
            if role == "CURRENT":
                require(digest == owner.login_phone_hash, "PHONE_MISMATCH", "当前手机号不匹配", 400)
            else:
                require(digest != owner.login_phone_hash, "PHONE_UNCHANGED", "请输入新的手机号", 400)
                require(not account, "PHONE_ALREADY_REGISTERED", "该手机号已被其他账号绑定", 409)
        return owner

    def _proof(self, row, phone_hash, purpose, role, code, version):
        matching = row and row.phone_hash == phone_hash and row.purpose == purpose and row.phone_role == role
        matching = matching and row.user_id == self.uid and (not self.uid or row.auth_version == version)
        matching = matching and row.context_hash == self.context_hash
        if matching and row.attempts >= 5:
            return BusinessError("SMS_CODE_LOCKED", "验证码尝试次数过多，请重新获取", 429)
        if not matching or row.expires_at <= utcnow() or row.status not in ("SENT", "UNKNOWN", "SENDING"):
            return BusinessError("SMS_CODE_INVALID", "验证码错误、已失效或用途不匹配，请重新获取", 400)
        if not hmac.compare_digest(row.code_hash, self.digest(f"sms-code:{row.id}:{code}")):
            row.attempts += 1
            if row.attempts == 5:
                row.status = "LOCKED"
            return BusinessError("SMS_CODE_INVALID", "验证码错误，请重试", 400)
        return None

    def _result(self, db, user):
        account = repo.user_account(db, user.id)
        return {"access_token": self.rt.security.token(user.id, account.auth_version if account else 0),
                "expires_in": self.rt.settings.access_token_minutes * 60,
                "user": IdentityService(self.rt, db, user.id).view(user)}

    def authenticated_consume(self, data, purpose, key, authorization):
        require(authorization.startswith("Bearer "), "AUTH_UNAUTHORIZED", "请先登录", 401)
        token = authorization[7:]
        replay_only = False
        with self.rt.db.session() as db:
            try:
                user, _ = IdentityService(self.rt, db).authenticate(token)
            except BusinessError as error:
                if error.code != "AUTH_UNAUTHORIZED":
                    raise
                # Binding revokes the old token. Permit only the exact committed operation
                # to recover its lost response; never authorize a fresh operation with it.
                claims = self.rt.security.decode(token)
                user = find_user(db, claims["sub"])
                row = repo.challenge(db, data.challenge_id)
                require(user and user.status == "ACTIVE" and row and row.status == "USED"
                        and row.user_id == user.id and row.auth_version == claims.get("ver", 0)
                        and row.consume_key_hash == self.digest("sms-consume:" + key)
                        and not db.scalar(select(RevokedToken.id).where(RevokedToken.jti == claims["jti"])),
                        "AUTH_UNAUTHORIZED", "登录状态已失效，请重新登录", 401)
                replay_only = True
            require(user.status == "ACTIVE", "AUTH_ACCOUNT_DISABLED", "账号不可用", 403)
            self.uid = user.id
        return self.consume(data, purpose, key, replay_only=replay_only)

    def consume(self, data, purpose, key, replay_only=False, operation=None, prepare=None):
        self.key(key)
        fingerprint = self.digest(dump(data.model_dump()))
        consume_key = self.digest("sms-consume:" + key)
        failure, result = None, None
        with self.rt.db.session() as db:
            if prepare:
                prepare(db)
            digest = self.phone_hash(data.phone)
            subject = repo.user_account(db, self.uid) if self.uid else repo.phone_account(db, digest)
            user = repo.user(db, self.uid or subject.user_id, lock=True) if self.uid or subject else None
            if user:
                require(user.status == "ACTIVE", "AUTH_ACCOUNT_DISABLED", "账号不可用", 403)
                subject = repo.user_account(db, user.id, lock=True)
            ids = {data.challenge_id}
            if purpose == "CHANGE_PHONE":
                ids.add(data.current_challenge_id)
            locked = {identity: repo.challenge(db, identity, lock=True) for identity in sorted(ids)}
            row = locked[data.challenge_id]
            if row and row.status == "USED" and row.consume_key_hash == consume_key:
                require(row.consume_request_hash == fingerprint, "IDEMPOTENCY_CONFLICT", "幂等键已用于不同账号操作", 409)
                require(row.purpose == purpose and row.phone_hash == digest and row.user_id == self.uid
                        and row.context_hash == self.context_hash
                        and row.result_encrypted and row.expires_at > utcnow(),
                        "SMS_CODE_INVALID", "原操作已失效，请重新登录", 400)
                result = json.loads(self.rt.security.decrypt(row.result_encrypted))
                claims = self.rt.security.decode(result["access_token"])
                result_user = repo.user(db, claims["sub"])
                result_account = repo.user_account(db, claims["sub"])
                require(result_user and result_user.status == "ACTIVE" and result_account
                        and claims.get("ver") == result_account.auth_version,
                        "AUTH_UNAUTHORIZED", "账号安全信息已更新，请重新登录", 401)
                IdentityService(self.rt, db).authenticate(result["access_token"])
                return result
            require(not replay_only, "AUTH_UNAUTHORIZED", "登录状态已失效，请重新登录", 401)
            failure = self._proof(row, digest, purpose, "TARGET", data.code, subject.auth_version if subject else 0)
            if not failure and purpose == "CHANGE_PHONE":
                require(subject and subject.login_phone_hash, "PHONE_NOT_BOUND", "请先绑定手机号", 409)
                failure = self._proof(locked.get(data.current_challenge_id), subject.login_phone_hash,
                                      purpose, "CURRENT", data.current_code, subject.auth_version)
            if not failure:
                result = (operation or self._apply)(db, purpose, data, digest, user, subject)
                row.status, row.used_at = "USED", utcnow()
                row.consume_key_hash, row.consume_request_hash = consume_key, fingerprint
                row.result_encrypted = self.rt.security.encrypt(dump(result))
                if purpose == "CHANGE_PHONE":
                    old = locked[data.current_challenge_id]
                    old.status, old.used_at = "USED", utcnow()
        if failure:
            raise failure  # Wrong-code counters have already committed, including on HTTP 400/429.
        return result

    def _apply(self, db, purpose, data, digest, user, account):
        if purpose == "REGISTER":
            require(not repo.phone_account(db, digest), "PHONE_ALREADY_REGISTERED", "该手机号已注册，请直接登录", 409)
            user = User(openid_hash=self.digest("phone-account:" + new_id()), nickname=data.nickname.strip() or "面试练习者",
                        credits=self.rt.settings.initial_credits)
            db.add(user)
            db.flush()
            account = UserAccount(user_id=user.id, auth_version=1, login_phone_hash=digest,
                login_phone_encrypted=self.rt.security.encrypt(data.phone), phone_verified_at=utcnow(),
                password_hash=password_hash(data.password) if data.password else None)
            db.add(account)
            db.flush()
            BillingService(self.rt, db, user.id).ledger("WELCOME", {"UNIVERSAL": user.credits}, "GRANTED", f"welcome:{user.id}")
            from app.modules.growth.service import GrowthService

            GrowthService(self.rt, db, user.id).registration(data.invite_code, data.promotion_code)
        elif purpose in ("LOGIN", "RESET_PASSWORD"):
            require(user and account and account.login_phone_hash == digest,
                    "AUTH_LOGIN_FAILED", "手机号或账号状态无效", 401)
            if purpose == "RESET_PASSWORD":
                account.password_hash, account.auth_version = password_hash(data.new_password), account.auth_version + 1
        else:
            require(user and user.id == self.uid, "AUTH_UNAUTHORIZED", "请先登录", 401)
            existing = repo.phone_account(db, digest)
            require(not existing or existing.user_id == self.uid, "PHONE_ALREADY_REGISTERED", "该手机号已被其他账号绑定", 409)
            if purpose == "BIND_PHONE":
                require(not (account and account.login_phone_hash), "PHONE_ALREADY_BOUND", "当前账号已绑定手机号", 409)
            if not account:
                account = UserAccount(user_id=self.uid, auth_version=0)
                db.add(account)
            account.login_phone_hash, account.login_phone_encrypted = digest, self.rt.security.encrypt(data.phone)
            account.phone_verified_at = utcnow()
            if purpose == "BIND_PHONE" and data.new_password:
                account.password_hash = password_hash(data.new_password)
            account.auth_version += 1
        db.flush()
        Service(self.rt, db, user.id).audit("PHONE_" + purpose, user.id)
        return self._result(db, user)

    def password_login(self, data, ip="local"):
        digest = self.phone_hash(data.phone)
        require(self.rt.cache.hit("phone:login:" + digest, 8, 300)
                and self.rt.cache.hit("phone:login:ip:" + self.digest(ip), 30, 300),
                "RATE_LIMITED", "登录尝试过多，请稍后重试", 429)
        with self.rt.db.session() as db:
            account = repo.phone_account(db, digest)
            user = repo.user(db, account.user_id, lock=True) if account else None
            account = repo.user_account(db, user.id, lock=True) if user else None
            encoded = account.password_hash if account and account.password_hash else "scrypt$" + "0" * 32 + "$" + "0" * 128
            valid = password_matches(data.password, encoded)
            require(valid and user and user.status == "ACTIVE" and account.login_phone_hash == digest,
                    "AUTH_LOGIN_FAILED", "手机号、密码或账号状态无效", 401)
            Service(self.rt, db, user.id).audit("PHONE_PASSWORD_LOGIN", user.id)
            return self._result(db, user)
