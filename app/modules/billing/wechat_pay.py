"""Business transactions for WeChat payments; never trust client-reported payment success."""

from datetime import timedelta
from uuid import UUID

from pydantic import ValidationError
from sqlalchemy import select

from app.core.errors import BusinessError, require
from app.core.security import utcnow
from app.db import payment_repository as repo
from app.db.models import Order
from app.db.payment_models import PaymentTransaction
from app.db.repository import owned
from app.db.wechat_models import WeChatIdentity
from app.modules.billing.eligibility import enforce, order_policy
from app.modules.billing.payment_policy import (
    DEVELOPMENT_PRICE,
    development_payment,
    require_payment_environment,
)
from app.modules.billing.service import BillingService
from app.modules.shared import Service
from app.providers.wechat import WeChatProvider
from app.providers.wechat_pay import WeChatPayProvider
from app.schemas.payments import WeChatPaymentResult


class WeChatPayments(Service):
    def configuration(self):
        row = repo.config(self.db)
        if row:
            return {**self.decrypt_json(row.config_encrypted), "enabled": row.enabled}
        s = self.rt.settings
        return {
            "merchant_id": s.wechat_pay_mch_id,
            "app_id": s.wechat_pay_app_id,
            "notify_url": s.wechat_pay_notify_url,
            "secret_ref": "env://wechat-pay",
            "app_id_bound": False,
            "modes": ["NATIVE", "JSAPI"],
            "enabled": False,
        }

    def provider(self, transaction=None):
        config = self.configuration()
        if transaction:
            # Previously issued orders must remain queryable when the channel is disabled or metadata changes.
            config.update(
                merchant_id=transaction.merchant_id,
                app_id=transaction.app_id,
                notify_url=transaction.notify_url,
                app_id_bound=True,
                secret_ref="env://wechat-pay",
            )
        return WeChatPayProvider(self.rt.settings, config)

    def readiness(self):
        config = self.configuration()
        result = self.provider().readiness()
        modes = config.get("modes", ["NATIVE", "JSAPI"])
        if "JSAPI" in modes and not self.rt.settings.wechat_pay_app_secret:
            modes = [m for m in modes if m != "JSAPI"]
        return {
            **result,
            "runtime_environment": self.rt.settings.environment,
            "wechat_test_payment": development_payment(self.rt.settings),
            "enabled": config.get("enabled", False),
            "methods": modes if config.get("enabled") and result["adapter_ready"] else [],
        }

    def start(self, order_id, data):
        # Each context commits before it exits. External side effects never rely on an uncommitted request.
        with self.rt.db.session() as db:
            prepared = WeChatPayments(self.rt, db, self.uid, self.rid)._prepare(order_id, data)
        if prepared["status"] == "PAID":
            return prepared
        with self.rt.db.session() as db:
            return WeChatPayments(self.rt, db, self.uid, self.rid)._execute(order_id)

    def _prepare(self, order_id, data):
        billing = BillingService(self.rt, self.db, self.uid, self.rid)
        user = billing.lock_user()
        require(user.status == "ACTIVE", "AUTH_ACCOUNT_DISABLED", "当前账号不可购买", 403)
        order = owned(self.db, Order, order_id, self.uid)
        require_payment_environment(self.rt.settings, order_policy(self.db, order))
        if order.status == "PAID":
            return {"status": "PAID", "order": billing.order_view(order)}
        require(order.status == "PENDING", "BILLING_INVALID_STATE", "订单不可支付", 409)
        require(
            data.method in self.readiness()["methods"],
            "WECHAT_PAY_NOT_CONFIGURED",
            "微信支付暂未开放，请稍后再试",
            503,
        )
        row = repo.transaction(self.db, order_id=order_id, lock=True)
        require(
            not row or row.method == data.method,
            "WECHAT_PAY_METHOD_CONFLICT",
            "该订单已在其他支付场景发起，请在原场景继续支付或关闭原订单",
            409,
        )
        if not row:
            from app.db.admin_models import OrderSnapshot

            policy = order_policy(self.db, order)
            enforce(self.db, user, policy)
            for pending in repo.pending_for_owner(self.db, self.uid, order.id):
                other = self.db.get(Order, pending.order_id)
                require(
                    not (policy.get("new_user_only") or order_policy(self.db, other).get("new_user_only")),
                    "WECHAT_PAY_STARTER_PENDING",
                    "新手套餐须单独完成支付，请先完成或关闭正在支付的订单",
                    409,
                )
            config = self.configuration()
            if development_payment(self.rt.settings):
                order.amount_minor = 1
                snapshot = self.db.scalar(select(OrderSnapshot).where(OrderSnapshot.order_id == order.id))
                require(snapshot, "BILLING_ORDER_SNAPSHOT_REQUIRED", "订单商品快照缺失，请重新创建订单", 409)
                snapshot.snapshot_json = {**snapshot.snapshot_json, "wechat_price_policy": DEVELOPMENT_PRICE}
                self.db.flush()
            expires = utcnow() + timedelta(minutes=30)
            description = ("天天AI面试-" + policy.get("name", order.product_code))[:127]
            payload = {
                "mchid": config["merchant_id"],
                "appid": config["app_id"],
                "description": description,
                "out_trade_no": UUID(order.id).hex,
                "notify_url": config["notify_url"],
                "time_expire": expires.isoformat(timespec="seconds"),
                "amount": {"total": order.amount_minor, "currency": order.currency},
            }
            require(
                order.currency == "CNY" and order.amount_minor > 0,
                "WECHAT_PAY_AMOUNT_INVALID",
                "微信支付金额或币种无效",
                409,
            )
            if data.method == "JSAPI":
                settings = self.rt.settings.model_copy(
                    update={
                        "wechat_app_id": config["app_id"],
                        "wechat_app_secret": self.rt.settings.wechat_pay_app_secret,
                    }
                )
                try:
                    openid = WeChatProvider(settings).exchange(data.code)
                except BusinessError as exc:
                    if exc.code != "AUTH_WECHAT_REJECTED":
                        raise
                    raise BusinessError("WECHAT_PAY_CODE_INVALID", "微信支付身份凭证无效，请重试原订单", 409) from None
                subject = self.rt.security.identity_hash("wechat-mini:" + config["app_id"] + ":" + openid)
                identity = self.db.scalar(
                    select(WeChatIdentity).where(
                        WeChatIdentity.subject_hash == subject,
                        WeChatIdentity.app_id == config["app_id"],
                        WeChatIdentity.user_id == self.uid,
                    )
                )
                require(
                    identity,
                    "WECHAT_PAY_IDENTITY_REQUIRED",
                    "请通过当前小程序微信账号登录并绑定手机号后支付",
                    403,
                )
                payload["payer"] = {"openid": openid}
            row = PaymentTransaction(
                order_id=order.id,
                out_trade_no=payload["out_trade_no"],
                method=data.method,
                merchant_id=config["merchant_id"],
                app_id=config["app_id"],
                notify_url=config["notify_url"],
                description=description,
                amount_minor=order.amount_minor,
                currency=order.currency,
                request_encrypted=self.encrypt_json(payload),
                status="PENDING",
                expires_at=expires,
            )
            self.db.add(row)
            self.db.flush()
            self.audit("WECHAT_PAY_STARTED", order.id)
        require(
            not development_payment(self.rt.settings) or row.amount_minor == 1,
            "WECHAT_PAY_PREVIOUS_PRICE",
            "此订单已按原金额发起微信支付，请先关闭订单，再重新下单进行0.01元联调",
            409,
        )
        require(
            row.status == "PENDING" and row.expires_at > utcnow(),
            "WECHAT_PAY_EXPIRED",
            "此笔支付已到期，请查询支付结果或关闭原订单后重新购买",
            409,
        )
        return {"status": "PREPARED"}

    def _execute(self, order_id):
        billing = BillingService(self.rt, self.db, self.uid, self.rid)
        order = owned(self.db, Order, order_id, self.uid)
        if order.status == "PAID":
            return {"status": "PAID", "order": billing.order_view(order)}
        row = repo.transaction(self.db, order_id=order_id)
        require(row and row.status == "PENDING", "WECHAT_PAY_INVALID_STATE", "订单不可继续支付", 409)
        if not row.result_encrypted:
            try:
                result = self.provider(row).prepay(row.method, self.decrypt_json(row.request_encrypted))
            except BusinessError as exc:
                if exc.code != "WECHAT_PAY_ORDER_PAID":
                    raise
                paid = self.settle(self.provider(row).query(row.out_trade_no))
                require(paid["status"] == "PAID", "WECHAT_PAY_INVALID_STATE", "请查询原订单支付结果", 409)
                return {"status": "PAID", "order": paid}
            billing.lock_user()
            row = repo.transaction(self.db, order_id=order_id, lock=True)
            if row.status == "PENDING":
                row.result_encrypted = self.encrypt_json(result)
        self.db.refresh(order)
        if order.status == "PAID":
            return {"status": "PAID", "order": billing.order_view(order)}
        require(
            row.status == "PENDING" and order.status == "PENDING",
            "WECHAT_PAY_INVALID_STATE",
            "订单已关闭",
            409,
        )
        result = self.decrypt_json(row.result_encrypted)
        return {
            "status": "PENDING",
            "method": row.method,
            "order_id": order_id,
            "expires_at": row.expires_at,
            "order": billing.order_view(order),
            "code_url": result.get("code_url"),
            "payment_parameters": self.provider(row).client_parameters(result["prepay_id"], row.app_id)
            if row.method == "JSAPI"
            else None,
        }

    def settle(self, raw):
        try:
            result = WeChatPaymentResult.model_validate(raw)
        except ValidationError:
            raise BusinessError("WECHAT_PAY_INVALID_RESPONSE", "微信支付交易结果格式无效", 400) from None
        known = repo.transaction(self.db, out_trade_no=result.out_trade_no)
        require(known, "WECHAT_PAY_ORDER_NOT_FOUND", "支付订单不存在", 404)
        order = self.db.get(Order, known.order_id)
        billing = BillingService(self.rt, self.db, order.user_id, self.rid)
        billing.lock_user()
        row = repo.transaction(self.db, order_id=order.id, lock=True)
        self.db.refresh(order)
        require(
            result.mchid == row.merchant_id
            and result.appid == row.app_id
            and result.amount.total == row.amount_minor == order.amount_minor
            and result.amount.currency == row.currency == order.currency,
            "WECHAT_PAY_ORDER_MISMATCH",
            "微信支付商户、应用或订单金额不匹配",
            400,
        )
        if result.trade_state == "SUCCESS":
            require(
                result.transaction_id and result.success_time and result.success_time.tzinfo,
                "WECHAT_PAY_INVALID_RESPONSE",
                "微信支付交易号或支付时间缺失",
                400,
            )
            require(row.status != "CLOSED", "WECHAT_PAY_INVALID_STATE", "微信支付状态不一致，请人工核查", 409)
            require(
                not row.transaction_id or row.transaction_id == result.transaction_id,
                "WECHAT_PAY_ORDER_MISMATCH",
                "微信支付交易号不一致",
                400,
            )
            trade = "wechat:" + result.transaction_id
            require(
                order.status in ("PENDING", "PAID", "REFUNDED")
                and (order.status == "PENDING" or order.provider_trade_no == trade),
                "WECHAT_PAY_INVALID_STATE",
                "订单渠道状态不一致",
                409,
            )
            changed = billing.confirm_paid(order, trade, result.success_time)
            row.status, row.transaction_id = "SUCCEEDED", result.transaction_id
            if changed:
                billing.audit("WECHAT_ORDER_PAID", order.id)
        elif result.trade_state in ("CLOSED", "REVOKED", "PAYERROR"):
            if row.status == "PENDING" and order.status == "PENDING":
                row.status, order.status = "CLOSED", "CANCELLED"
        elif result.trade_state == "REFUND":
            # Do not revoke entitlements without a confirmed full refund and the platform's refund policy.
            require(row.status == "SUCCEEDED", "WECHAT_PAY_INVALID_STATE", "退款订单须人工核对", 409)
        self.db.flush()
        row.updated_at = utcnow()
        self.db.refresh(order)
        return billing.order_view(order)

    def refresh(self, order_id):
        order = owned(self.db, Order, order_id, self.uid)
        row = repo.transaction(self.db, order_id=order.id)
        if not row or order.status != "PENDING":
            return BillingService(self.rt, self.db, self.uid).order_view(order)
        require(
            self.rt.cache.hit("wechat-pay-query:" + order.id, 30, seconds=60),
            "RATE_LIMITED",
            "支付结果查询过于频繁，请稍后再试",
            429,
        )
        return self.settle(self.query_result(row))

    def query_result(self, row):
        try:
            return self.provider(row).query(row.out_trade_no)
        except BusinessError as exc:
            if exc.code != "WECHAT_PAY_ORDER_NOT_FOUND" or row.expires_at > utcnow():
                raise
            # A signed ORDER_NOT_EXIST after the fixed WeChat expiry cannot later become a payable order.
            return {
                "mchid": row.merchant_id,
                "appid": row.app_id,
                "out_trade_no": row.out_trade_no,
                "trade_state": "CLOSED",
                "amount": {"total": row.amount_minor, "currency": row.currency},
            }

    def close(self, order_id):
        order = owned(self.db, Order, order_id, self.uid)
        row = repo.transaction(self.db, order_id=order.id)
        require(row, "WECHAT_PAY_ORDER_NOT_FOUND", "此订单尚未发起微信支付", 409)
        if order.status == "PENDING":
            result = self.refresh(order_id)
            if result["status"] == "PENDING":
                try:
                    self.provider(row).close(row.out_trade_no)
                except BusinessError as exc:
                    if exc.code != "WECHAT_PAY_ORDER_PAID":
                        raise
                # Confirm close by querying the signed server response; never cancel a paid order locally.
                return self.settle(self.provider(row).query(row.out_trade_no))
            return result
        return BillingService(self.rt, self.db, self.uid).order_view(order)


def receive_notification(runtime, headers, raw, request_id=None):
    with runtime.db.session() as db:
        svc = WeChatPayments(runtime, db, request_id=request_id)
        result = svc.provider().notification(headers, raw)
        svc.settle(result)


def reconcile_pending(runtime, limit=10):
    """Bounded scheduled recovery for missing callbacks, also while the sales channel is disabled."""
    with runtime.db.session() as db:
        ids = list(
            db.scalars(
                select(PaymentTransaction.id)
                .where(PaymentTransaction.status == "PENDING")
                .order_by(PaymentTransaction.updated_at)
                .limit(limit)
            )
        )
    succeeded, failed = 0, 0
    for payment_id in ids:
        try:
            with runtime.db.session() as db:
                row = db.get(PaymentTransaction, payment_id)
                if not row or row.status != "PENDING":
                    continue
                svc = WeChatPayments(runtime, db)
                result = svc.query_result(row)
                svc.settle(result)
                if row.status == "PENDING" and row.expires_at <= utcnow():
                    svc.provider(row).close(row.out_trade_no)
                    svc.settle(svc.provider(row).query(row.out_trade_no))
                succeeded += 1
        except BusinessError:
            failed += 1
            # Rotate failed attempts too, so a provider issue cannot starve newer paid orders.
            with runtime.db.session() as db:
                row = db.get(PaymentTransaction, payment_id)
                if row:
                    row.updated_at = utcnow()
    return {"checked": len(ids), "succeeded": succeeded, "failed": failed}
