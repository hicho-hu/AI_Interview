"""Bounded WeChat code exchange; never expose AppSecret, code or session_key."""

import httpx

from app.core.errors import BusinessError, require


class WeChatProvider:
    def __init__(self, settings):
        self.settings = settings

    def exchange(self, code):
        settings = self.settings
        require(settings.wechat_app_id and settings.wechat_app_secret,
                "AUTH_WECHAT_NOT_CONFIGURED", "尚未配置微信登录", 503)
        try:
            response = httpx.get("https://api.weixin.qq.com/sns/jscode2session",
                params={"appid": settings.wechat_app_id, "secret": settings.wechat_app_secret,
                        "js_code": code, "grant_type": "authorization_code"}, timeout=10,
                follow_redirects=False)
            result = response.json() if response.is_success else {}
        except (httpx.HTTPError, ValueError):
            raise BusinessError("AUTH_PROVIDER_UNAVAILABLE", "微信登录暂不可用，请稍后重试", 503) from None
        require(isinstance(result, dict) and isinstance(result.get("openid"), str)
                and 0 < len(result["openid"]) <= 128 and not result.get("errcode"),
                "AUTH_WECHAT_REJECTED", "微信登录凭证无效或已使用，请重新授权", 401)
        return result["openid"]
