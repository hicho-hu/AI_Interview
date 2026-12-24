"""Check local WeChat Pay configuration; --remote only queries an unpayable synthetic order number."""

import json
import sys
import uuid

from app.core.config import Settings
from app.core.errors import BusinessError
from app.providers.wechat_pay import WeChatPayProvider


def main():
    settings = Settings()
    config = {
        "merchant_id": settings.wechat_pay_mch_id,
        "app_id": settings.wechat_pay_app_id,
        "notify_url": settings.wechat_pay_notify_url,
        "secret_ref": "env://wechat-pay",
        "app_id_bound": True,
    }
    provider = WeChatPayProvider(settings, config)
    readiness = provider.readiness()
    # The platform, rather than a local certificate check, determines AppID binding.
    result = {
        "parameters_ready": readiness["adapter_ready"],
        "missing": readiness["missing"],
        "binding_verified": False,
        "creates_order": False,
        "charges_money": False,
    }
    if "--remote" in sys.argv and readiness["adapter_ready"]:
        try:
            provider.query(uuid.uuid4().hex)
        except BusinessError as exc:
            result["merchant_connection"] = "ok" if exc.code == "WECHAT_PAY_ORDER_NOT_FOUND" else "failed"
            if result["merchant_connection"] == "failed":
                result["error_code"] = exc.code
    print(json.dumps(result, ensure_ascii=False))
    return 0 if readiness["adapter_ready"] and result.get("merchant_connection") != "failed" else 1


if __name__ == "__main__":
    raise SystemExit(main())
