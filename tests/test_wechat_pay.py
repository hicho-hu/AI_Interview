import base64
import json
import time
from concurrent.futures import ThreadPoolExecutor
from datetime import timedelta
from pathlib import Path

import httpx
import pytest
from alembic.config import Config
from cryptography.hazmat.primitives import hashes, serialization
from cryptography.hazmat.primitives.asymmetric import padding, rsa
from cryptography.hazmat.primitives.ciphers.aead import AESGCM
from sqlalchemy import inspect, select

from alembic import command
from app.core.security import utcnow
from app.db.admin_models import OrderSnapshot, PaymentConfig
from app.db.models import Order, Usage
from app.db.payment_models import PaymentTransaction
from app.db.wechat_models import WeChatIdentity
from app.modules.billing.wechat_pay import WeChatPayments, reconcile_pending
from app.providers.wechat import WeChatProvider
from scripts.export_schema_sql import render_wechat_pay_sql
from tests.conftest import data, login
from tests.test_admin import admin_login


@pytest.fixture
def pay(client, tmp_path, monkeypatch):
    rt = client.app.state.runtime
    merchant = rsa.generate_private_key(public_exponent=65537, key_size=2048)
    platform = rsa.generate_private_key(public_exponent=65537, key_size=2048)
    private_file, public_file = tmp_path / "merchant.pem", tmp_path / "platform.pem"
    private_file.write_bytes(
        merchant.private_bytes(
            serialization.Encoding.PEM, serialization.PrivateFormat.PKCS8, serialization.NoEncryption()
        )
    )
    public_file.write_bytes(
        platform.public_key().public_bytes(
            serialization.Encoding.PEM, serialization.PublicFormat.SubjectPublicKeyInfo
        )
    )
    s = rt.settings
    s.wechat_pay_merchant_serial = "AABBCCDD11223344"
    s.wechat_pay_private_key_path, s.wechat_pay_public_key_path = private_file, public_file
    s.wechat_pay_public_key_id, s.wechat_pay_api_v3_key = "PUB_KEY_ID_SYNTHETIC_12345", "s" * 32
    s.wechat_pay_app_secret = "synthetic-app-secret"
    config = {
        "merchant_id": "9988776655",
        "app_id": "wx0123456789abcdef",
        "app_id_bound": True,
        "secret_ref": "env://wechat-pay",
        "notify_url": "https://example.invalid/api/v1/billing/wechat/notify",
        "modes": ["NATIVE", "JSAPI"],
        "enabled": True,
        "environment": "production",
    }
    with rt.db.session() as db:
        db.add(
            PaymentConfig(
                channel="WECHAT",
                environment="production",
                enabled=True,
                version=1,
                config_encrypted=WeChatPayments(rt, db).encrypt_json(config),
            )
        )
    state = {"requests": [], "orders": {}, "paid": False, "closed": False, "timeout": False, "tamper": False}

    def signed(content, timestamp=None):
        raw = content if isinstance(content, bytes) else json.dumps(content).encode()
        stamp, nonce = str(timestamp or int(time.time())), "synthetic-nonce"
        signature = platform.sign(
            stamp.encode() + b"\n" + nonce.encode() + b"\n" + raw + b"\n", padding.PKCS1v15(), hashes.SHA256()
        )
        return raw, {
            "Wechatpay-Timestamp": stamp,
            "Wechatpay-Nonce": nonce,
            "Wechatpay-Serial": s.wechat_pay_public_key_id,
            "Wechatpay-Signature": base64.b64encode(signature).decode(),
        }

    def transaction(out_trade_no):
        original = state["orders"][out_trade_no]
        return {
            **{k: original[k] for k in ("mchid", "appid", "out_trade_no", "amount")},
            "trade_state": "SUCCESS" if state["paid"] else "CLOSED" if state["closed"] else "NOTPAY",
            **(
                {"transaction_id": "synthetic-tx-" + out_trade_no, "success_time": utcnow().isoformat()}
                if state["paid"]
                else {}
            ),
        }

    def request(method, url, **kwargs):
        raw = kwargs.get("content") or b""
        path = url.removeprefix("https://api.mch.weixin.qq.com")
        headers = kwargs["headers"]
        import re

        auth = dict(re.findall(r'(\w+)="([^"]+)"', headers["Authorization"]))
        message = f"{method}\n{path}\n{auth['timestamp']}\n{auth['nonce_str']}\n".encode() + raw + b"\n"
        merchant.public_key().verify(
            base64.b64decode(auth["signature"]), message, padding.PKCS1v15(), hashes.SHA256()
        )
        state["requests"].append((method, path, raw))
        assert "AppSecret" not in raw.decode() and s.wechat_pay_app_secret not in raw.decode()
        assert (
            kwargs["follow_redirects"] is False and headers["Wechatpay-Serial"] == s.wechat_pay_public_key_id
        )
        if method == "POST" and path in ("/v3/pay/transactions/native", "/v3/pay/transactions/jsapi"):
            body = json.loads(raw)
            state["orders"][body["out_trade_no"]] = body
            if state["timeout"]:
                state["timeout"] = False
                raise httpx.ReadTimeout("synthetic timeout")
            payload = (
                {"code_url": "weixin://wxpay/bizpayurl?pr=synthetic"}
                if path.endswith("native")
                else {"prepay_id": "wxSyntheticPrepay123"}
            )
            status = 200
        elif path.endswith("/close"):
            state["closed"] = True
            payload, status = b"", 204
        else:
            payload, status = transaction(path.split("/")[-1].split("?")[0]), 200
        content, signature_headers = signed(payload)
        if state["tamper"]:
            content += b" "
        return httpx.Response(status, content=content, headers=signature_headers)

    monkeypatch.setattr(httpx, "request", request)
    state.update(signed=signed, transaction=transaction, config=config)
    return state


def order(client, headers, key="purchase", product="SINGLE"):
    return data(
        client.post(
            "/api/v1/billing/orders",
            headers={**headers, "Idempotency-Key": key},
            json={"product_code": product},
        )
    )


def start(client, headers, purchase, method="NATIVE", code=None, key="start"):
    return client.post(
        "/api/v1/billing/orders/" + purchase["id"] + "/wechat-pay",
        headers={**headers, "Idempotency-Key": key},
        json={"method": method, **({"code": code} if code else {})},
    )


def notify(client, pay, purchase, overrides=None):
    result = pay["transaction"](purchase["id"].replace("-", ""))
    result.update(overrides or {})
    nonce, associated = "123456789012", "transaction"
    ciphertext = AESGCM(client.app.state.runtime.settings.wechat_pay_api_v3_key.encode()).encrypt(
        nonce.encode(), json.dumps(result).encode(), associated.encode()
    )
    raw, headers = pay["signed"](
        {
            "event_type": "TRANSACTION.SUCCESS",
            "resource": {
                "algorithm": "AEAD_AES_256_GCM",
                "original_type": "transaction",
                "nonce": nonce,
                "associated_data": associated,
                "ciphertext": base64.b64encode(ciphertext).decode(),
            },
        }
    )
    return client.post("/api/v1/billing/wechat/notify", content=raw, headers=headers)


def test_native_request_signed_cached_and_unpaid_until_server_confirmation(client, pay):
    headers, uid = login(client)
    catalog = data(client.get("/api/v1/billing/products", headers=headers))
    assert catalog["payment_enabled"] and not catalog["mock_payment_enabled"]
    purchase = order(client, headers)
    first = data(start(client, headers, purchase))
    assert first["method"] == "NATIVE" and first["code_url"].startswith("weixin://")
    assert data(start(client, headers, purchase, key="another")) == first
    assert len(pay["requests"]) == 1
    assert (
        data(client.get("/api/v1/billing/orders/" + purchase["id"], headers=headers))["status"] == "PENDING"
    )
    assert (
        client.post(
            "/api/v1/billing/orders/" + purchase["id"] + "/dev-pay",
            headers={**headers, "Idempotency-Key": "dev"},
        ).status_code
        == 503
    )
    with client.app.state.runtime.db.session() as db:
        assert db.scalar(select(Usage).where(Usage.usage_type == "PURCHASE")) is None


def test_signed_callback_and_query_grant_once_and_persist_after_channel_disabled(client, pay):
    headers, uid = login(client)
    purchase = order(client, headers)
    data(start(client, headers, purchase))
    pay["paid"] = True
    rt = client.app.state.runtime
    with rt.db.session() as db:
        row = db.scalar(select(PaymentConfig))
        row.enabled = False
    for _ in range(2):
        assert notify(client, pay, purchase).status_code == 204
    result = data(
        client.post("/api/v1/billing/orders/" + purchase["id"] + "/wechat-pay/query", headers=headers)
    )
    assert result["status"] == "PAID" and result["payment_channel"] == "WECHAT"
    with rt.db.session() as db:
        assert len(db.scalars(select(Usage).where(Usage.usage_type == "PURCHASE")).all()) == 1
        assert db.scalar(select(PaymentTransaction)).transaction_id.startswith("synthetic-tx-")


def test_timeout_keeps_original_number_and_request_before_retry(client, pay):
    headers, _ = login(client)
    purchase = order(client, headers)
    pay["timeout"] = True
    assert start(client, headers, purchase).status_code == 503
    with client.app.state.runtime.db.session() as db:
        assert db.scalar(select(PaymentTransaction)).result_encrypted is None
    data(start(client, headers, purchase, key="retry"))
    assert pay["requests"][0][2] == pay["requests"][1][2]


@pytest.mark.parametrize(
    "field,value",
    [
        ("mchid", "different-merchant"),
        ("appid", "wrong-app"),
        ("amount", {"total": 1, "currency": "CNY"}),
        ("out_trade_no", "unknown"),
    ],
)
def test_invalid_signed_business_data_never_grants(client, pay, field, value):
    headers, _ = login(client)
    purchase = order(client, headers)
    data(start(client, headers, purchase))
    pay["paid"] = True
    assert notify(client, pay, purchase, {field: value}).status_code in (400, 404)
    assert (
        data(client.get("/api/v1/billing/orders/" + purchase["id"], headers=headers))["status"] == "PENDING"
    )


def test_bad_or_old_signature_is_rejected_without_grant(client, pay):
    headers, _ = login(client)
    purchase = order(client, headers)
    data(start(client, headers, purchase))
    pay["tamper"] = True
    assert (
        client.post(
            "/api/v1/billing/orders/" + purchase["id"] + "/wechat-pay/query", headers=headers
        ).status_code
        == 502
    )
    raw, signature = pay["signed"]({"resource": {}}, timestamp=int(time.time()) - 600)
    assert client.post("/api/v1/billing/wechat/notify", content=raw, headers=signature).status_code == 401


def test_jsapi_only_uses_authenticated_matching_wechat_identity(client, pay, monkeypatch):
    headers, uid = login(client)
    purchase = order(client, headers)
    monkeypatch.setattr(WeChatProvider, "exchange", lambda self, code: "synthetic-openid")
    assert start(client, headers, purchase, "JSAPI", "fresh-code").status_code == 403
    rt = client.app.state.runtime
    with rt.db.session() as db:
        db.add(
            WeChatIdentity(
                app_id=pay["config"]["app_id"],
                user_id=uid,
                subject_hash=rt.security.identity_hash(
                    "wechat-mini:" + pay["config"]["app_id"] + ":synthetic-openid"
                ),
            )
        )
    result = data(start(client, headers, purchase, "JSAPI", "new-code"))
    assert result["payment_parameters"]["signType"] == "RSA" and "openid" not in json.dumps(result)
    assert "fresh-code" not in pay["requests"][-1][2].decode()
    assert start(client, headers, purchase, "NATIVE").status_code == 409


def test_query_and_close_enforce_owner_and_close_only_after_wechat_confirmation(client, pay):
    headers, _ = login(client)
    purchase = order(client, headers)
    data(start(client, headers, purchase))
    other, _ = login(client, "another")
    count = len(pay["requests"])
    assert start(client, other, purchase).status_code == 404
    assert (
        client.post(
            "/api/v1/billing/orders/" + purchase["id"] + "/wechat-pay/query", headers=other
        ).status_code
        == 404
    )
    assert len(pay["requests"]) == count
    close = data(
        client.post(
            "/api/v1/billing/orders/" + purchase["id"] + "/wechat-pay/close",
            headers={**headers, "Idempotency-Key": "close"},
        )
    )
    assert close["status"] == "CANCELLED"
    assert (
        data(
            client.post(
                "/api/v1/billing/orders/" + purchase["id"] + "/wechat-pay/close",
                headers={**headers, "Idempotency-Key": "again"},
            )
        )["status"]
        == "CANCELLED"
    )


def test_concurrent_callbacks_and_scheduled_query_do_not_duplicate_credits(client, pay):
    headers, _ = login(client)
    purchase = order(client, headers)
    data(start(client, headers, purchase))
    pay["paid"] = True
    with ThreadPoolExecutor(max_workers=3) as pool:
        codes = list(pool.map(lambda _: notify(client, pay, purchase).status_code, range(3)))
    assert codes == [204] * 3
    assert reconcile_pending(client.app.state.runtime)["checked"] == 0
    with client.app.state.runtime.db.session() as db:
        assert len(db.scalars(select(Usage).where(Usage.usage_type == "PURCHASE")).all()) == 1


def test_scheduled_recovery_confirms_lost_callback(client, pay):
    headers, _ = login(client)
    purchase = order(client, headers)
    data(start(client, headers, purchase))
    pay["paid"] = True
    assert reconcile_pending(client.app.state.runtime)["succeeded"] == 1
    assert data(client.get("/api/v1/billing/orders/" + purchase["id"], headers=headers))["status"] == "PAID"


def test_config_enable_requires_binding_and_keys_and_exposes_only_readiness(client, pay):
    admin, _ = admin_login(client)
    body = {**pay["config"], "app_id_bound": False, "reason": "测试未绑定商户时禁止开启"}
    assert (
        client.put(
            "/api/v1/admin/payment-channels/WECHAT", headers={**admin, "Idempotency-Key": "bad"}, json=body
        ).status_code
        == 409
    )
    body["app_id_bound"] = True
    assert data(
        client.put(
            "/api/v1/admin/payment-channels/WECHAT", headers={**admin, "Idempotency-Key": "ok"}, json=body
        )
    )["enabled"]
    result = client.get("/api/v1/admin/payment-channels", headers=admin)
    assert client.app.state.runtime.settings.wechat_pay_app_secret not in result.text
    assert client.app.state.runtime.settings.wechat_pay_api_v3_key not in result.text


def test_wechat_payment_migration_comments_sql_and_downgrade_guard(client, pay):
    rt = client.app.state.runtime
    config = Config("alembic.ini")
    config.attributes["database_url"] = rt.settings.database_url
    command.downgrade(config, "q6fa829ce15")
    assert "payment_transactions" not in inspect(rt.db.engine).get_table_names()
    command.upgrade(config, "head")
    table = PaymentTransaction.__table__
    assert table.comment and all(col.comment for col in table.columns)
    assert render_wechat_pay_sql() == Path("docs/sql/update_20261222_wechat_pay_mysql.sql").read_text()
    headers, _ = login(client)
    purchase = order(client, headers)
    data(start(client, headers, purchase))
    with pytest.raises(RuntimeError, match="支付上下文"):
        command.downgrade(config, "q6fa829ce15")


def test_starter_packages_cannot_start_parallel_real_payments(client, pay):
    headers, _ = login(client)
    products = data(client.get("/api/v1/billing/products", headers=headers))["items"]
    starter = next((p["code"] for p in products if p.get("new_user_only")), None)
    if starter is None:
        pytest.skip("catalog has no starter package")
    first = order(client, headers, "starter", starter)
    data(start(client, headers, first))
    normal = order(client, headers, "normal-before-starter-finished")
    assert start(client, headers, normal).status_code == 409
    with client.app.state.runtime.db.session() as db:
        row = db.scalar(select(PaymentTransaction))
        row.expires_at = utcnow() - timedelta(minutes=1)
    assert start(client, headers, first).status_code == 409


def test_starter_waits_for_previously_started_regular_payment(client, pay):
    headers, _ = login(client)
    products = data(client.get("/api/v1/billing/products", headers=headers))["items"]
    starter = next((p["code"] for p in products if p.get("new_user_only")), None)
    if starter is None:
        pytest.skip("catalog has no starter package")
    regular = order(client, headers, "regular-first")
    data(start(client, headers, regular))
    newcomer = order(client, headers, "starter-second", starter)
    assert start(client, headers, newcomer).status_code == 409


@pytest.mark.parametrize("environment", ["development", "production", "test"])
def test_wechat_price_is_server_controlled_and_accounts_for_actual_amount(client, pay, environment):
    headers, _ = login(client)
    rt = client.app.state.runtime
    rt.settings.environment = environment
    catalog = data(client.get("/api/v1/billing/products", headers=headers))
    advertised = next(p for p in catalog["items"] if p["code"] == "SINGLE")["amount_minor"]
    expected = 1 if environment == "development" else advertised
    assert advertised > 1
    purchase = order(client, headers)
    assert purchase["amount_minor"] == expected
    assert purchase["wechat_test_payment"] == (environment == "development")
    result = data(start(client, headers, purchase))
    assert result["order"]["amount_minor"] == expected
    body = json.loads(pay["requests"][0][2])
    assert body["amount"] == {"total": expected, "currency": "CNY"}
    pay["paid"] = True
    assert notify(client, pay, purchase).status_code == 204
    with rt.db.session() as db:
        assert db.scalar(select(Usage).where(Usage.usage_type == "PURCHASE")).amount_minor == expected
        assert db.get(Order, purchase["id"]).amount_minor == expected
        assert db.scalar(select(OrderSnapshot)).snapshot_json["amount_minor"] == advertised
    assert next(p for p in data(client.get("/api/v1/billing/products", headers=headers))["items"]
                if p["code"] == "SINGLE")["amount_minor"] == advertised


def test_development_callback_rejects_catalog_amount_instead_of_one_cent(client, pay):
    headers, _ = login(client)
    client.app.state.runtime.settings.environment = "development"
    purchase = order(client, headers)
    data(start(client, headers, purchase))
    pay["paid"] = True
    assert notify(client, pay, purchase, {"amount": {"total": 990, "currency": "CNY"}}).status_code == 400
    assert data(client.get("/api/v1/billing/orders/" + purchase["id"], headers=headers))["status"] == "PENDING"
    assert notify(client, pay, purchase).status_code == 204


def test_production_cannot_charge_or_fulfil_development_discount_order(client, pay):
    headers, _ = login(client)
    rt = client.app.state.runtime
    rt.settings.environment = "development"
    purchase = order(client, headers)
    rt.settings.environment = "production"
    assert start(client, headers, purchase).status_code == 409
    assert not pay["requests"]
    rt.settings.environment = "development"
    data(start(client, headers, purchase))
    pay["paid"] = True
    rt.settings.environment = "production"
    assert notify(client, pay, purchase).status_code == 409
    with rt.db.session() as db:
        assert db.scalar(select(Usage).where(Usage.usage_type == "PURCHASE")) is None
    rt.settings.environment = "development"
    assert notify(client, pay, purchase).status_code == 204


def test_issued_original_price_is_never_rewritten_to_one_cent(client, pay):
    headers, _ = login(client)
    purchase = order(client, headers)
    data(start(client, headers, purchase))
    original = pay["requests"][0][2]
    client.app.state.runtime.settings.environment = "development"
    response = start(client, headers, purchase, key="retry-after-mode-change")
    assert response.status_code == 409 and response.json()["code"] == "WECHAT_PAY_PREVIOUS_PRICE"
    assert len(pay["requests"]) == 1
    with client.app.state.runtime.db.session() as db:
        tx = db.scalar(select(PaymentTransaction))
        assert tx.amount_minor == purchase["amount_minor"]
        assert WeChatPayments(client.app.state.runtime, db).decrypt_json(tx.request_encrypted)["amount"] == json.loads(original)["amount"]


def test_pending_order_before_channel_enable_gets_development_price_on_start(client, pay):
    headers, _ = login(client)
    rt = client.app.state.runtime
    rt.settings.environment = "development"
    with rt.db.session() as db:
        db.scalar(select(PaymentConfig)).enabled = False
    purchase = order(client, headers)
    assert purchase["amount_minor"] > 1
    with rt.db.session() as db:
        db.scalar(select(PaymentConfig)).enabled = True
    started = data(start(client, headers, purchase))
    assert started["order"]["amount_minor"] == 1
    assert started["order"]["wechat_test_payment"] is True


def test_client_cannot_select_one_cent_in_production(client, pay):
    headers, _ = login(client)
    client.app.state.runtime.settings.environment = "production"
    rejected = client.post("/api/v1/billing/orders", headers={**headers, "Idempotency-Key": "bad-price"},
        json={"product_code": "SINGLE", "amount_minor": 1})
    assert rejected.status_code == 422
    purchase = order(client, headers)
    rejected = client.post("/api/v1/billing/orders/" + purchase["id"] + "/wechat-pay",
        headers={**headers, "Idempotency-Key": "bad-env"}, json={"method": "NATIVE", "environment": "development"})
    assert rejected.status_code == 422 and not pay["requests"]


def test_development_enable_command_commits_config_and_system_audit(client, pay, monkeypatch):
    from app.db.admin_models import AdminAudit
    from scripts import setup_wechat_pay

    rt = client.app.state.runtime
    settings = rt.settings
    settings.environment = "development"
    settings.wechat_pay_mch_id = pay["config"]["merchant_id"]
    settings.wechat_pay_app_id = pay["config"]["app_id"]
    settings.wechat_pay_notify_url = pay["config"]["notify_url"]
    with rt.db.session() as db:
        row = db.scalar(select(PaymentConfig))
        row.enabled = False
        row.config_encrypted = WeChatPayments(rt, db).encrypt_json({**pay["config"], "app_id_bound": False})
    monkeypatch.setattr(setup_wechat_pay, "Settings", lambda: settings)
    monkeypatch.setattr("sys.argv", ["setup_wechat_pay", "--enable-development"])
    setup_wechat_pay.main()
    with rt.db.session() as db:
        config = db.scalar(select(PaymentConfig))
        assert config.enabled and config.version == 2
        assert WeChatPayments(rt, db).decrypt_json(config.config_encrypted)["app_id_bound"] is True
        audit = db.scalar(select(AdminAudit).where(AdminAudit.action == "WECHAT_DEVELOPMENT_ENABLED"))
        assert audit and audit.admin_id is None and audit.result == "SUCCESS"
        assert audit.request_id == "cli:wechat-pay"
    assert not pay["requests"]


def test_development_enable_command_cannot_enable_production(client, pay, monkeypatch):
    from app.core.errors import BusinessError
    from app.db.admin_models import AdminAudit
    from scripts import setup_wechat_pay

    rt = client.app.state.runtime
    rt.settings.environment = "production"
    with rt.db.session() as db:
        db.scalar(select(PaymentConfig)).enabled = False
    monkeypatch.setattr(setup_wechat_pay, "Settings", lambda: rt.settings)
    monkeypatch.setattr("sys.argv", ["setup_wechat_pay", "--enable-development"])
    with pytest.raises(BusinessError, match="仅用于development"):
        setup_wechat_pay.main()
    with rt.db.session() as db:
        config = db.scalar(select(PaymentConfig))
        assert not config.enabled and config.version == 1
        assert db.scalar(select(AdminAudit.id)) is None
