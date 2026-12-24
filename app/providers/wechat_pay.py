"""WeChat Pay API v3 using cryptography's established RSA and AES-GCM primitives."""

import base64
import json
import re
import secrets
import time
from pathlib import Path
from urllib.parse import urlencode, urlsplit

import httpx
from cryptography.exceptions import InvalidSignature, InvalidTag
from cryptography.hazmat.primitives import hashes, serialization
from cryptography.hazmat.primitives.asymmetric import padding, rsa
from cryptography.hazmat.primitives.ciphers.aead import AESGCM

from app.core.errors import BusinessError, require

BASE_URL = "https://api.mch.weixin.qq.com"


def valid_notify_url(value):
    parsed = urlsplit(value)
    return bool(
        parsed.scheme == "https"
        and parsed.hostname
        and parsed.path
        and not (parsed.query or parsed.fragment or parsed.username or parsed.password)
    )


class WeChatPayProvider:
    def __init__(self, settings, config):
        self.settings, self.config = settings, config

    def load_keys(self):
        try:
            private = serialization.load_pem_private_key(
                Path(self.settings.wechat_pay_private_key_path).read_bytes(), password=None
            )
            public = serialization.load_pem_public_key(
                Path(self.settings.wechat_pay_public_key_path).read_bytes()
            )
            require(
                isinstance(private, rsa.RSAPrivateKey)
                and private.key_size >= 2048
                and isinstance(public, rsa.RSAPublicKey)
                and public.key_size >= 2048,
                "WECHAT_PAY_NOT_CONFIGURED",
                "微信支付RSA密钥文件无效",
                503,
            )
            return private, public
        except (OSError, ValueError, TypeError):
            raise BusinessError(
                "WECHAT_PAY_NOT_CONFIGURED", "微信支付密钥文件未配置或不可读取", 503
            ) from None

    def readiness(self):
        s, c = self.settings, self.config
        missing = []
        for label, valid in (
            ("merchant_id", bool(re.fullmatch(r"[0-9]{6,20}", c.get("merchant_id", "")))),
            ("app_id", bool(re.fullmatch(r"wx[A-Za-z0-9]{16}", c.get("app_id", "")))),
            ("AppID商户绑定", c.get("app_id_bound") is True),
            ("notify_url", valid_notify_url(c.get("notify_url", ""))),
            ("secret_ref", c.get("secret_ref") == "env://wechat-pay"),
            ("商户证书序列号", bool(re.fullmatch(r"[A-Fa-f0-9]{8,64}", s.wechat_pay_merchant_serial))),
            ("API v3密钥", len(s.wechat_pay_api_v3_key.encode()) == 32),
            (
                "微信支付公钥ID",
                bool(re.fullmatch(r"PUB_KEY_ID_[A-Za-z0-9_]{8,128}", s.wechat_pay_public_key_id)),
            ),
        ):
            if not valid:
                missing.append(label)
        try:
            self.load_keys()
        except BusinessError:
            missing.append("商户私钥/微信支付公钥文件")
        return {"adapter_ready": not missing, "missing": missing}

    def require_ready(self):
        require(
            self.readiness()["adapter_ready"],
            "WECHAT_PAY_NOT_CONFIGURED",
            "微信支付尚未开通，请管理员完成商户绑定及支付参数配置",
            503,
        )

    def sign(self, message):
        private, _ = self.load_keys()
        return base64.b64encode(private.sign(message.encode(), padding.PKCS1v15(), hashes.SHA256())).decode()

    def verify(self, headers, content):
        values = {name.lower(): value for name, value in headers.items()}
        timestamp, nonce = values.get("wechatpay-timestamp", ""), values.get("wechatpay-nonce", "")
        require(
            values.get("wechatpay-serial") == self.settings.wechat_pay_public_key_id
            and timestamp.isdigit()
            and abs(time.time() - int(timestamp)) <= 300
            and bool(re.fullmatch(r"[A-Za-z0-9_-]{1,128}", nonce)),
            "WECHAT_PAY_SIGNATURE_INVALID",
            "微信支付响应验签失败",
            401,
        )
        try:
            signature = base64.b64decode(values.get("wechatpay-signature", ""), validate=True)
            _, public = self.load_keys()
            public.verify(
                signature,
                timestamp.encode() + b"\n" + nonce.encode() + b"\n" + content + b"\n",
                padding.PKCS1v15(),
                hashes.SHA256(),
            )
        except (InvalidSignature, ValueError, TypeError):
            raise BusinessError("WECHAT_PAY_SIGNATURE_INVALID", "微信支付响应验签失败", 401) from None

    def request(self, method, path, body=None):
        self.require_ready()
        raw = json.dumps(body, ensure_ascii=False, separators=(",", ":")) if body is not None else ""
        timestamp, nonce = str(int(time.time())), secrets.token_hex(16)
        signature = self.sign(f"{method}\n{path}\n{timestamp}\n{nonce}\n{raw}\n")
        authorization = (
            f'WECHATPAY2-SHA256-RSA2048 mchid="{self.config["merchant_id"]}",'
            f'nonce_str="{nonce}",timestamp="{timestamp}",'
            f'serial_no="{self.settings.wechat_pay_merchant_serial}",signature="{signature}"'
        )
        try:
            response = httpx.request(
                method,
                BASE_URL + path,
                content=raw.encode() if raw else None,
                headers={
                    "Authorization": authorization,
                    "Wechatpay-Serial": self.settings.wechat_pay_public_key_id,
                    "Content-Type": "application/json",
                    "Accept": "application/json",
                },
                timeout=10,
                follow_redirects=False,
            )
        except httpx.HTTPError:
            raise BusinessError(
                "WECHAT_PAY_UNAVAILABLE", "微信支付暂未返回结果，请查询原订单后重试", 503
            ) from None
        require(len(response.content) <= 100_000, "WECHAT_PAY_INVALID_RESPONSE", "微信支付返回异常", 502)
        try:
            self.verify(response.headers, response.content)
        except BusinessError as exc:
            if exc.code != "WECHAT_PAY_SIGNATURE_INVALID":
                raise
            # An upstream verification failure must not invalidate the customer's authenticated session.
            raise BusinessError("WECHAT_PAY_SIGNATURE_INVALID", "微信支付返回结果验签失败，请稍后查询原订单", 502) from None
        if response.status_code == 204:
            return {}
        try:
            result = response.json()
            require(isinstance(result, dict), "WECHAT_PAY_INVALID_RESPONSE", "微信支付返回异常", 502)
        except ValueError:
            raise BusinessError("WECHAT_PAY_INVALID_RESPONSE", "微信支付返回异常", 502) from None
        if not response.is_success:
            error = result.get("code")
            if error in ("APPID_MCHID_NOT_MATCH", "APPID_NOT_EXIST", "MCH_NOT_EXISTS"):
                raise BusinessError("WECHAT_PAY_BINDING_REQUIRED", "请先完成微信支付商户号与AppID的绑定", 503)
            if error == "ORDERPAID":
                raise BusinessError("WECHAT_PAY_ORDER_PAID", "微信已收款，请查询原订单支付结果", 409)
            if error == "ORDER_NOT_EXIST":
                raise BusinessError("WECHAT_PAY_ORDER_NOT_FOUND", "微信暂未查到此笔支付，请重试原订单", 404)
            raise BusinessError("WECHAT_PAY_UNAVAILABLE", "微信支付未完成，请查询原订单后重试", 503)
        return result

    def prepay(self, method, payload):
        result = self.request("POST", "/v3/pay/transactions/" + method.lower(), payload)
        if method == "NATIVE":
            value = result.get("code_url")
            require(
                isinstance(value, str)
                and len(value) <= 2048
                and value.startswith("weixin://wxpay/bizpayurl?"),
                "WECHAT_PAY_INVALID_RESPONSE",
                "微信支付二维码返回异常",
                502,
            )
            return {"code_url": value}
        value = result.get("prepay_id")
        require(
            isinstance(value, str) and bool(re.fullmatch(r"[A-Za-z0-9_-]{6,128}", value)),
            "WECHAT_PAY_INVALID_RESPONSE",
            "微信预支付返回异常",
            502,
        )
        return {"prepay_id": value}

    def query(self, out_trade_no):
        return self.request(
            "GET",
            "/v3/pay/transactions/out-trade-no/"
            + out_trade_no
            + "?"
            + urlencode({"mchid": self.config["merchant_id"]}),
        )

    def close(self, out_trade_no):
        return self.request(
            "POST",
            "/v3/pay/transactions/out-trade-no/" + out_trade_no + "/close",
            {"mchid": self.config["merchant_id"]},
        )

    def client_parameters(self, prepay_id, app_id):
        timestamp, nonce, package = str(int(time.time())), secrets.token_hex(16), "prepay_id=" + prepay_id
        return {
            "timeStamp": timestamp,
            "nonceStr": nonce,
            "package": package,
            "signType": "RSA",
            "paySign": self.sign(f"{app_id}\n{timestamp}\n{nonce}\n{package}\n"),
        }

    def notification(self, headers, raw):
        self.verify(headers, raw)
        try:
            body = json.loads(raw)
            resource = body["resource"]
            require(
                body["event_type"] == "TRANSACTION.SUCCESS"
                and resource["algorithm"] == "AEAD_AES_256_GCM"
                and resource.get("original_type") == "transaction",
                "WECHAT_PAY_INVALID_NOTIFY",
                "支付通知类型无效",
                400,
            )
            result = AESGCM(self.settings.wechat_pay_api_v3_key.encode()).decrypt(
                resource["nonce"].encode(),
                base64.b64decode(resource["ciphertext"], validate=True),
                resource.get("associated_data", "").encode(),
            )
            result = json.loads(result)
            require(
                isinstance(result, dict) and result.get("trade_state") == "SUCCESS",
                "WECHAT_PAY_INVALID_NOTIFY",
                "支付通知结果无效",
                400,
            )
            return result
        except (InvalidTag, ValueError, KeyError, TypeError, AttributeError):
            raise BusinessError("WECHAT_PAY_INVALID_NOTIFY", "支付通知格式或解密结果无效", 400) from None
