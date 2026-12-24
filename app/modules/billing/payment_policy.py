"""Server-controlled WeChat development pricing; catalog prices and production pricing stay unchanged."""

from app.core.errors import require

DEVELOPMENT_PRICE = "WECHAT_DEVELOPMENT_ONE_CENT"


def development_payment(settings):
    return settings.environment == "development"


def require_payment_environment(settings, policy):
    require(not (settings.environment == "production" and policy.get("wechat_price_policy") == DEVELOPMENT_PRICE),
            "BILLING_TEST_PAYMENT_IN_PRODUCTION", "开发联调订单不能在生产环境支付或到账，请重新创建正式订单", 409)
