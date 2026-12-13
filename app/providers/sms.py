"""Aliyun SMS transport. No automatic retries: SendSms has no provider idempotency."""

import json
import re
from typing import Any

from aliyunsdkcore.acs_exception.exceptions import ClientException, ServerException
from aliyunsdkcore.client import AcsClient
from aliyunsdkcore.request import CommonRequest
from pydantic import BaseModel, ConfigDict, Field, ValidationError

from app.core.errors import BusinessError, require


class SMSResponse(BaseModel):
    model_config = ConfigDict(extra="allow")
    code: str = Field(alias="Code", strict=True)
    biz_id: str = Field("", alias="BizId", strict=True)
    request_id: str = Field("", alias="RequestId", strict=True)


def sms_error(code):
    mapped = {
        "isv.BUSINESS_LIMIT_CONTROL": ("SMS_RATE_LIMITED", "短信发送过于频繁，请稍后重试", 429),
        "isv.AMOUNT_NOT_ENOUGH": ("SMS_BALANCE_INSUFFICIENT", "短信服务余额不足，请联系管理员", 503),
        "isv.SMS_SIGNATURE_ILLEGAL": ("SMS_SIGN_INVALID", "短信签名不可用，请联系管理员", 503),
        "isv.SMS_TEMPLATE_ILLEGAL": ("SMS_TEMPLATE_INVALID", "短信模板不可用，请联系管理员", 503),
        "isv.TEMPLATE_MISSING_PARAMETERS": ("SMS_TEMPLATE_INVALID", "短信模板变量配置不完整", 503),
        "isv.RAM_PERMISSION_DENY": ("SMS_ACCESS_DENIED", "短信服务授权不足，请联系管理员", 503),
        "Forbidden.RAM": ("SMS_ACCESS_DENIED", "短信服务授权不足，请联系管理员", 503),
        "InvalidAccessKeyId.NotFound": ("SMS_CREDENTIALS_INVALID", "短信密钥不可用，请联系管理员", 503),
        "SignatureDoesNotMatch": ("SMS_CREDENTIALS_INVALID", "短信密钥不可用，请联系管理员", 503),
        "isv.MOBILE_NUMBER_ILLEGAL": ("SMS_PHONE_INVALID", "请输入有效的中国大陆手机号", 422),
    }
    return BusinessError(*mapped.get(code, ("SMS_UNAVAILABLE", "短信服务暂不可用，请稍后重试", 503)))


class AliyunSMS:
    def __init__(self, settings):
        self.settings = settings

    def request(self, action, params):
        settings = self.settings
        require(
            settings.sms_aliyun_access_key_id and settings.sms_aliyun_access_key_secret,
            "SMS_NOT_CONFIGURED", "短信专用密钥尚未配置", 503,
        )
        client = AcsClient(
            settings.sms_aliyun_access_key_id,
            settings.sms_aliyun_access_key_secret,
            "cn-hangzhou",
            auto_retry=False,
            connect_timeout=min(settings.sms_timeout_seconds, 5),
            timeout=settings.sms_timeout_seconds,
            debug=False,
            verify=True,
        )
        request = CommonRequest(domain="dysmsapi.aliyuncs.com", version="2017-05-25", action_name=action)
        request.set_protocol_type("https")
        request.set_method("POST")
        request.set_accept_format("json")
        for key, value in params.items():
            request.add_body_params(key, value)
        try:
            output = SMSResponse.model_validate_json(client.do_action_with_exception(request))
        except (ClientException, ServerException) as error:
            # SDK exception text may contain signed requests, phone numbers or credentials.
            raise sms_error(error.get_error_code()) from None
        except (ValidationError, ValueError, TypeError, OSError):
            raise BusinessError("SMS_RESPONSE_INVALID", "短信服务响应异常，请稍后重试", 503) from None
        if output.code != "OK":
            raise sms_error(output.code) from None
        return output

    def send_code(self, phone, code, reference=""):
        settings = self.settings
        require(settings.sms_mode == "aliyun", "SMS_DISABLED", "短信服务暂未启用", 503)
        require(
            settings.sms_sign_name and settings.sms_template_code,
            "SMS_NOT_CONFIGURED", "短信签名或验证码模板尚未配置", 503,
        )
        phone = re.sub(r"^\+86", "", phone.strip())
        require(re.fullmatch(r"1[3-9][0-9]{9}", phone), "SMS_PHONE_INVALID", "请输入有效的中国大陆手机号", 422)
        require(re.fullmatch(r"[0-9]{6}", code), "SMS_CODE_INVALID", "短信验证码须为6位数字", 422)
        require(not reference or re.fullmatch(r"[A-Za-z0-9_-]{1,64}", reference),
                "SMS_REFERENCE_INVALID", "短信请求编号无效", 422)
        params = {
            "PhoneNumbers": phone,
            "SignName": settings.sms_sign_name,
            "TemplateCode": settings.sms_template_code,
            "TemplateParam": json.dumps({**settings.sms_template_params, settings.sms_code_variable: code}),
        }
        if reference:
            params["OutId"] = reference
        response = self.request("SendSms", params)
        require(response.biz_id, "SMS_RESPONSE_INVALID", "短信服务未返回发送回执", 503)
        return {"delivery": "aliyun", "biz_id": response.biz_id, "request_id": response.request_id}

    def account_assets(self):
        """Read-only discovery; return just SMS-owned fields, never signed requests."""
        result: dict[str, Any] = {}
        for action, source, destination, fields in (
            ("QuerySmsSignList", "SmsSignList", "signatures", ("SignName", "AuditStatus")),
            ("QuerySmsTemplateList", "SmsTemplateList", "templates",
             ("TemplateCode", "TemplateName", "AuditStatus", "OuterTemplateType", "SignatureName", "TemplateContent")),
        ):
            rows = []
            total = 0
            # Discover every page so a configured item beyond the first 50 is not reported missing.
            for page in range(1, 101):
                response = self.request(action, {"PageIndex": page, "PageSize": 50})
                payload = response.model_extra or {}
                items = payload.get(source)
                total = payload.get("TotalCount")
                require(isinstance(items, list) and type(total) is int and total >= 0
                        and all(isinstance(row, dict) for row in items),
                        "SMS_RESPONSE_INVALID", "短信服务响应异常，请稍后重试", 503)
                rows.extend({key: row.get(key) for key in fields} for row in items)
                if len(rows) >= total:
                    break
                require(bool(items) and page < 100, "SMS_RESPONSE_INVALID", "短信资源列表未能完整获取", 503)
            result[destination] = rows
            result[destination + "_total"] = total
        return result
