"""Official mini-program codes; provider credentials never reach clients."""

import httpx

from app.core.errors import BusinessError, require


def mini_code(rt, token):
    settings = rt.settings
    require(
        settings.wechat_app_id and settings.wechat_app_secret,
        "SHARE_CODE_NOT_CONFIGURED",
        "尚未配置小程序码服务",
        503,
    )
    cache_key = "wechat:mini-code:access-token:" + settings.wechat_app_id
    cached = rt.cache.get(cache_key)
    access_token = rt.security.decrypt(cached) if cached else None
    try:
        if not access_token:
            response = httpx.get(
                "https://api.weixin.qq.com/cgi-bin/token",
                params={
                    "grant_type": "client_credential",
                    "appid": settings.wechat_app_id,
                    "secret": settings.wechat_app_secret,
                },
                timeout=10,
                follow_redirects=False,
            )
            value = response.json() if response.is_success else {}
            require(
                value.get("access_token"),
                "SHARE_CODE_UNAVAILABLE",
                "小程序码服务暂不可用，请检查微信配置",
                503,
            )
            access_token = value["access_token"]
            rt.cache.put(
                cache_key,
                rt.security.encrypt(access_token),
                max(30, min(int(value.get("expires_in", 7200)), 7200) - 120),
            )
        response = httpx.post(
            "https://api.weixin.qq.com/wxa/getwxacodeunlimit",
            params={"access_token": access_token},
            json={
                "scene": token,
                "page": "pages/share/index",
                "width": 360,
                "check_path": True,
                "env_version": "release",
            },
            timeout=15,
            follow_redirects=False,
        )
        require(
            response.is_success
            and response.content.startswith(b"\x89PNG\r\n\x1a\n")
            and len(response.content) <= 1024 * 1024,
            "SHARE_CODE_UNAVAILABLE",
            "小程序码暂不可用，请确认分享页面已发布，且服务器IP已加入微信白名单",
            503,
        )
        return response.content
    except (httpx.HTTPError, ValueError, TypeError) as exc:
        raise BusinessError(
            "SHARE_CODE_UNAVAILABLE", "小程序码服务连接失败，可先使用好友分享或复制文案", 503
        ) from exc
