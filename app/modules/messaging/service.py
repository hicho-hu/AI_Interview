"""SMS availability and read-only cloud checks; account flows own challenge lifecycle."""

import re

from app.core.errors import BusinessError
from app.providers.sms import AliyunSMS


class SMSService:
    def __init__(self, settings):
        self.settings = settings

    def status(self, probe=False):
        settings = self.settings
        required = {
            "SMS_ALIYUN_ACCESS_KEY_ID": settings.sms_aliyun_access_key_id,
            "SMS_ALIYUN_ACCESS_KEY_SECRET": settings.sms_aliyun_access_key_secret,
            "SMS_SIGN_NAME": settings.sms_sign_name,
            "SMS_TEMPLATE_CODE": settings.sms_template_code,
        }
        result = {
            "provider": "aliyun", "mode": settings.sms_mode,
            "credentials_configured": bool(settings.sms_aliyun_access_key_id and settings.sms_aliyun_access_key_secret),
            "sign_name": settings.sms_sign_name, "template_code": settings.sms_template_code,
            "missing": [key for key, value in required.items() if not value],
            "enabled": settings.sms_mode == "aliyun", "ready": False,
            "cloud_checked": False,
        }
        result["configured"] = not result["missing"]
        if not probe:
            return result
        try:
            cloud = AliyunSMS(settings).account_assets()
        except BusinessError as error:
            result["error"] = {"code": error.code, "message": error.message}
            return result
        result["cloud_checked"] = True
        result["cloud"] = cloud
        sign = next((r for r in cloud["signatures"] if r["SignName"] == settings.sms_sign_name), None)
        template = next((r for r in cloud["templates"] if r["TemplateCode"] == settings.sms_template_code), None)
        variables = set(re.findall(r"\$\{([A-Za-z][A-Za-z0-9_]*)\}", (template or {}).get("TemplateContent") or ""))
        result["sign_approved"] = bool(sign and sign["AuditStatus"] == "AUDIT_STATE_PASS")
        result["template_approved"] = bool(template and template["AuditStatus"] == "AUDIT_STATE_PASS")
        result["code_template"] = bool(template and template["OuterTemplateType"] == 0)
        result["template_variables_match"] = variables == {settings.sms_code_variable, *settings.sms_template_params}
        result["template_sign_match"] = bool(template and template.get("SignatureName") == settings.sms_sign_name)
        result["ready"] = all((result["enabled"], result["configured"], result["sign_approved"],
                               result["template_approved"], result["code_template"],
                               result["template_variables_match"], result["template_sign_match"]))
        return result
