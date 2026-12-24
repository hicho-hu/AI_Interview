import json

import pytest
from aliyunsdkcore.acs_exception.exceptions import ClientException, ServerException

from app.core.config import Settings
from app.core.errors import BusinessError
from app.modules.messaging.service import SMSService
from app.providers.sms import AliyunSMS
from tests.conftest import data, login
from tests.test_admin import admin_login


def settings(**overrides):
    values = {
        "_env_file": None, "sms_mode": "aliyun",
        "sms_aliyun_access_key_id": "sms-test-access-key",
        "sms_aliyun_access_key_secret": "sms-test-access-secret",
        "sms_sign_name": "天天AI面试", "sms_template_code": "SMS_123456",
    }
    return Settings(**{**values, **overrides})


def fake_client(monkeypatch, result=None, error=None):
    calls, options = [], []

    class Client:
        def __init__(self, *args, **kwargs):
            options.append((args, kwargs))

        def do_action_with_exception(self, request):
            calls.append(request)
            if error:
                raise error
            value = result(request) if callable(result) else result
            return json.dumps(value).encode()

    monkeypatch.setattr("app.providers.sms.AcsClient", Client)
    return calls, options


def test_disabled_default_and_private_credential_configuration():
    assert Settings(_env_file=None).sms_mode == "managed"
    config = settings()
    assert config.sms_aliyun_access_key_id not in repr(config)
    assert config.sms_aliyun_access_key_secret not in repr(config)
    with pytest.raises(ValueError, match="短信专用密钥") as caught:
        settings(sms_sign_name="")
    assert config.sms_aliyun_access_key_secret not in str(caught.value)
    with pytest.raises(ValueError, match="不能覆盖验证码变量"):
        settings(sms_template_params={"code": "123456"})


def test_send_code_uses_dedicated_credentials_https_and_no_automatic_retry(monkeypatch):
    calls, options = fake_client(monkeypatch, {"Code": "OK", "BizId": "receipt-1", "RequestId": "request-1"})
    config = settings(sms_code_variable="otp", sms_template_params={"min": "5"},
                      aliyun_access_key_id="separate-oss-key", aliyun_access_key_secret="separate-oss-secret")
    result = AliyunSMS(config).send_code("+8613800138000", "012345", "challenge-1")
    assert result == {"delivery": "aliyun", "biz_id": "receipt-1", "request_id": "request-1"}
    assert len(calls) == 1
    assert options[0][0][:2] == (config.sms_aliyun_access_key_id, config.sms_aliyun_access_key_secret)
    assert options[0][1]["auto_retry"] is False
    assert options[0][1]["verify"] is True
    assert options[0][1]["debug"] is False
    request = calls[0]
    assert request.get_protocol_type() == "https" and request.get_method() == "POST"
    assert request.get_domain() == "dysmsapi.aliyuncs.com"
    params = request.get_body_params()
    assert params["PhoneNumbers"] == "13800138000" and params["OutId"] == "challenge-1"
    assert json.loads(params["TemplateParam"]) == {"otp": "012345", "min": "5"}
    assert "012345" not in json.dumps(result) and "13800138000" not in json.dumps(result)


@pytest.mark.parametrize("phone,code,reference,error_code", [
    ("13800138000,13900139000", "123456", "", "SMS_PHONE_INVALID"),
    ("13800138000", "１２３４５６", "", "SMS_CODE_INVALID"),
    ("13800138000", "12345", "", "SMS_CODE_INVALID"),
    ("13800138000", "123456", "bad\nreference", "SMS_REFERENCE_INVALID"),
])
def test_invalid_sms_input_never_calls_cloud(monkeypatch, phone, code, reference, error_code):
    calls, _ = fake_client(monkeypatch)
    with pytest.raises(BusinessError) as caught:
        AliyunSMS(settings()).send_code(phone, code, reference)
    assert caught.value.code == error_code
    assert calls == []


def test_disabled_sms_never_calls_cloud(monkeypatch):
    calls, _ = fake_client(monkeypatch)
    with pytest.raises(BusinessError, match="暂未启用"):
        AliyunSMS(settings(sms_mode="disabled")).send_code("13800138000", "123456")
    assert calls == []


@pytest.mark.parametrize("error", [
    ClientException("SDK.ServerUnreachable", "secret-key 13800138000 code=123456"),
    ServerException("isv.RAM_PERMISSION_DENY", "secret-key 13800138000 code=123456", 403, "request-id"),
])
def test_sdk_errors_are_sanitized_and_sends_are_not_retried(monkeypatch, error):
    calls, _ = fake_client(monkeypatch, error=error)
    with pytest.raises(BusinessError) as caught:
        AliyunSMS(settings()).send_code("13800138000", "123456")
    assert len(calls) == 1
    assert "secret-key" not in str(caught.value) and "13800138000" not in str(caught.value)
    assert "123456" not in str(caught.value)
    assert caught.value.__suppress_context__


@pytest.mark.parametrize("response,expected", [
    ({"Code": "isv.BUSINESS_LIMIT_CONTROL", "Message": "sensitive details"}, "SMS_RATE_LIMITED"),
    ({"Code": "isv.AMOUNT_NOT_ENOUGH"}, "SMS_BALANCE_INSUFFICIENT"),
    ({"Code": "unexpected-private-error"}, "SMS_UNAVAILABLE"),
    ({"Code": "OK"}, "SMS_RESPONSE_INVALID"),
    ({"data": "not-the-provider-contract"}, "SMS_RESPONSE_INVALID"),
])
def test_business_errors_and_malformed_success_are_rejected(monkeypatch, response, expected):
    fake_client(monkeypatch, response)
    with pytest.raises(BusinessError) as caught:
        AliyunSMS(settings()).send_code("13800138000", "123456")
    assert caught.value.code == expected


def test_read_only_cloud_checks_all_pages_and_template_variables(monkeypatch):
    def response(request):
        params = request.get_body_params()
        if request.get_action_name() == "QuerySmsSignList":
            name = "另一个签名" if params["PageIndex"] == 1 else "天天AI面试"
            return {"Code": "OK", "TotalCount": 2,
                    "SmsSignList": [{"SignName": name, "AuditStatus": "AUDIT_STATE_PASS"}]}
        return {"Code": "OK", "TotalCount": 1, "SmsTemplateList": [{
            "TemplateCode": "SMS_123456", "TemplateName": "验证码", "OuterTemplateType": 0,
            "AuditStatus": "AUDIT_STATE_PASS", "TemplateContent": "验证码${code}，有效期${min}分钟。",
            "SignatureName": "天天AI面试",
        }]}
    calls, _ = fake_client(monkeypatch, response)
    result = SMSService(settings(sms_template_params={"min": "5"})).status(probe=True)
    assert result["ready"] and result["cloud_checked"]
    assert len(calls) == 3 and all(r.get_action_name() != "SendSms" for r in calls)
    text = json.dumps(result)
    assert "sms-test-access-key" not in text and "sms-test-access-secret" not in text
    assert not SMSService(settings()).status(probe=True)["ready"]


def test_empty_cloud_account_is_reported_as_not_ready(monkeypatch):
    def response(request):
        key = "SmsSignList" if request.get_action_name() == "QuerySmsSignList" else "SmsTemplateList"
        return {"Code": "OK", "TotalCount": 0, key: []}
    fake_client(monkeypatch, response)
    result = SMSService(settings()).status(probe=True)
    assert not result["ready"] and result["cloud_checked"]
    assert not result["sign_approved"] and not result["template_approved"]


def test_sms_status_requires_system_permission_and_exposes_no_credentials(client, monkeypatch):
    user, _ = login(client)
    assert client.get("/api/v1/admin/sms/status").status_code == 401
    assert client.get("/api/v1/admin/sms/status", headers=user).status_code == 401
    finance, _ = admin_login(client, "finance", "FINANCE")
    assert client.get("/api/v1/admin/sms/status", headers=finance).status_code == 403
    root, _ = admin_login(client)
    runtime = client.app.state.runtime
    runtime.settings.sms_aliyun_access_key_id = "private-test-key"
    runtime.settings.sms_aliyun_access_key_secret = "private-test-secret"
    calls, _ = fake_client(monkeypatch)
    result = data(client.get("/api/v1/admin/sms/status", headers=root))
    assert result["credentials_configured"] and not result["enabled"] and not result["ready"]
    assert all(not row["configured"] for row in result["purposes"])
    assert "private-test-key" not in json.dumps(result) and "private-test-secret" not in json.dumps(result)
    assert calls == []  # status does not contact a paid service or trigger a send
