"""Authenticated HTTPS batch delivery. Redirects and unverified TLS are never used."""

import ssl
from urllib.parse import urlsplit, urlunsplit

import httpx
from pydantic import ValidationError

from app.core.errors import BusinessError, require
from app.schemas.question_sync import BatchReceipt


def endpoint_url(value, environment):
    parsed = urlsplit(value.strip())
    local = parsed.hostname in {"localhost", "127.0.0.1", "::1"}
    require(
        parsed.hostname
        and not parsed.username
        and not parsed.password
        and not parsed.query
        and not parsed.fragment
        and (parsed.scheme == "https" or (parsed.scheme == "http" and local and environment != "production")),
        "SYNC_URL_INVALID",
        "同步地址必须是HTTPS；本机测试可用HTTP回环地址",
        422,
    )
    path = parsed.path.rstrip("/")
    require(path in {"", "/api", "/api/v1"}, "SYNC_URL_INVALID", "请填写服务根地址、/api或/api/v1前缀", 422)
    return urlunsplit((parsed.scheme, parsed.netloc, "/api/v1/question-sync/batches", "", ""))


def send_batch(settings, endpoint, payload):
    context = ssl.create_default_context(
        cafile=str(settings.question_sync_ca_file) if settings.question_sync_ca_file else None
    )
    try:
        with httpx.Client(
            timeout=httpx.Timeout(30, connect=8), verify=context, follow_redirects=False
        ) as client:
            response = client.post(
                endpoint,
                json=payload,
                headers={
                    "Authorization": "Bearer " + settings.question_sync_token,
                    "X-Question-Sync-Client": settings.question_sync_client_id,
                },
            )
        if not response.is_success:
            raise BusinessError("SYNC_HTTP_" + str(response.status_code), "云端尚未确认同步批次", 503)
        body = response.json()
        require(body.get("code") == "OK", "SYNC_RESPONSE_INVALID", "云端返回了无效同步回执", 503)
        return BatchReceipt.model_validate(body["data"]).model_dump()
    except httpx.TransportError as exc:
        code = "SYNC_TLS_ERROR" if "CERTIFICATE_VERIFY_FAILED" in str(exc) else "SYNC_NETWORK_ERROR"
        raise BusinessError(code, "同步连接暂不可用，批次保留等待重试", 503) from None
    except (ValueError, KeyError, ValidationError):
        raise BusinessError("SYNC_RESPONSE_INVALID", "云端返回了无效同步回执", 503) from None
