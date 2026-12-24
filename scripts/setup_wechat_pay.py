"""Save a disabled draft, or explicitly enable development payments after merchant binding."""

import sys

from app.core.config import Settings
from app.core.errors import require
from app.core.security import Security
from app.db.admin_models import AdminAudit, PaymentConfig
from app.db.payment_repository import config as current_config
from app.db.repository import Database
from app.modules.shared import dump
from app.providers.wechat_pay import WeChatPayProvider


def main():
    settings = Settings()
    database = Database(settings)
    try:
        with database.session() as db:
            current = current_config(db)
            enable = "--enable-development" in sys.argv
            require(not enable or settings.environment == "development", "PAYMENT_ENVIRONMENT_REQUIRED",
                    "此开通命令仅用于development联调，生产渠道请通过管台配置", 409)
            if current and not enable:
                print("微信支付正式配置已存在；保留原配置，请在管台编辑。")
                return
            payload = {
                "merchant_id": settings.wechat_pay_mch_id,
                "app_id": settings.wechat_pay_app_id,
                "notify_url": settings.wechat_pay_notify_url,
                "secret_ref": "env://wechat-pay",
                "app_id_bound": enable,
                "modes": ["NATIVE", "JSAPI"],
                "enabled": enable,
                "environment": "production",
            }
            if enable:
                WeChatPayProvider(settings, payload).require_ready()
                require(settings.wechat_pay_app_secret, "PAYMENT_NOT_CONFIGURED", "小程序AppSecret未配置", 409)
            if current:
                current.config_encrypted = Security(settings).encrypt(dump(payload))
                current.enabled, current.version = enable, current.version + 1
            else:
                current = PaymentConfig(channel="WECHAT", environment="production", enabled=enable, version=1,
                    config_encrypted=Security(settings).encrypt(dump(payload)))
                db.add(current)
            db.flush()
            db.add(AdminAudit(admin_id=None,
                action="WECHAT_DEVELOPMENT_ENABLED" if enable else "WECHAT_DRAFT_CREATED",
                resource_id=current.id, reason="本机CLI初始化微信支付配置；开启仅允许development并由用户确认商户绑定",
                result="SUCCESS", ip="local", request_id="cli:wechat-pay"))
        print("development微信支付已开启，新发起订单实际支付0.01元。" if enable else
              "微信支付草稿已保存；真实支付关闭，待绑定完成后从管台开启。")
    finally:
        database.engine.dispose()


if __name__ == "__main__":
    main()
