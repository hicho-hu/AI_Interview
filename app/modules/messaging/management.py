"""Versioned project SMS mappings, synced from Aliyun without changing cloud approvals."""

import re

from app.core.errors import require
from app.core.security import utcnow
from app.db import sms_repository as repo
from app.db.sms_models import SMSTemplateConfig
from app.modules.admin.auth import AdminAuth
from app.providers.sms import AliyunSMS
from app.schemas.sms import SMSTemplateInput

PURPOSES = {
    "REGISTER": "用户注册验证码", "LOGIN": "手机号登录验证码", "BIND_PHONE": "绑定手机号验证码",
    "CHANGE_PHONE": "修改手机号验证码", "RESET_PASSWORD": "找回密码验证码",
}
CONFIG_FIELDS = "id purpose version enabled sign_name template_code code_variable template_params ttl_seconds reason created_by created_at"


class SMSManagementService:
    def __init__(self, runtime, db, admin=None, request=None):
        self.rt, self.db, self.admin, self.request = runtime, db, admin, request

    def channel(self, lock=False):
        row = repo.channel(self.db, lock)
        require(row, "SMS_SCHEMA_MISSING", "请先执行短信数据库迁移", 503)
        return row

    def audit(self, action, resource, reason):
        require(self.admin, "ADMIN_REQUIRED", "需要管理员操作", 403)
        AdminAuth(self.rt, self.db, self.request).audit(self.admin.id, action, resource, reason)

    def assets(self):
        return self.channel().assets

    def check(self, config):
        assets = self.assets()
        sign = next((r for r in assets.get("signatures", []) if r["SignName"] == config.sign_name), None)
        template = next((r for r in assets.get("templates", []) if r["TemplateCode"] == config.template_code), None)
        require(sign and sign["AuditStatus"] == "AUDIT_STATE_PASS", "SMS_SIGN_INVALID", "请选择已通过审核的短信签名", 409)
        require(template and template["AuditStatus"] == "AUDIT_STATE_PASS" and template["OuterTemplateType"] == 0,
                "SMS_TEMPLATE_INVALID", "请选择已通过审核的验证码模板", 409)
        require(template["SignatureName"] == config.sign_name, "SMS_TEMPLATE_SIGN_MISMATCH", "模板与签名的关联不一致", 409)
        variables = set(re.findall(r"\$\{([A-Za-z][A-Za-z0-9_]*)\}", template.get("TemplateContent") or ""))
        require(variables == {config.code_variable, *config.template_params},
                "SMS_TEMPLATE_PARAMS_INVALID", "模板变量与配置不一致，请填写验证码变量及其他固定参数", 422)
        return template

    def config_view(self, row):
        from app.core.errors import BusinessError

        value = {key: getattr(row, key) for key in CONFIG_FIELDS.split()}
        value["created_at"] = row.created_at.isoformat()
        value["purpose_label"] = PURPOSES[row.purpose]
        try:
            template = self.check(row)
            value.update(approved=True, template_name=template["TemplateName"], content=template["TemplateContent"])
        except BusinessError as error:
            value.update(approved=False, validation_message=error.message, template_name="", content="")
        return value

    def view(self):
        row = self.channel()
        configurations = {r.purpose: self.config_view(r) for r in repo.configurations(self.db)}
        credentials = bool(self.rt.settings.sms_aliyun_access_key_id and self.rt.settings.sms_aliyun_access_key_secret)
        blocked = self.rt.settings.sms_mode == "disabled"
        purposes = [{"purpose": key, "purpose_label": label, "configured": key in configurations,
                     "available": bool(row.enabled and not blocked and credentials and configurations.get(key, {}).get("enabled")
                                       and configurations.get(key, {}).get("approved")),
                     **configurations.get(key, {})} for key, label in PURPOSES.items()]
        return {"provider": "aliyun", "enabled": row.enabled, "mode": "aliyun" if row.enabled else "disabled",
                "credentials_configured": credentials, "cloud_checked": row.synced_at is not None,
                "environment_blocked": blocked,
                "synced_at": row.synced_at.isoformat() if row.synced_at else None, "assets": row.assets, "purposes": purposes,
                "ready": any(r["available"] for r in purposes),
                "limits": {"resend_seconds": 60, "phone_hour": 5, "phone_day": 10, "ip_hour": 20,
                           "global_day": self.rt.settings.sms_daily_limit, "max_attempts": 5}}

    def methods(self):
        view = self.view()
        return {"purposes": {r["purpose"]: r["available"] for r in view["purposes"]},
                "dev_login_enabled": self.rt.settings.dev_login_enabled}

    def sync(self, reason):
        self.channel(lock=True)
        assets = AliyunSMS(self.rt.settings).account_assets()
        row = self.channel()
        row.assets, row.synced_at, row.updated_by = assets, utcnow(), self.admin.id
        self.db.flush()
        configured = []
        approved_signs = {r["SignName"] for r in assets["signatures"] if r["AuditStatus"] == "AUDIT_STATE_PASS"}
        for purpose, label in PURPOSES.items():
            if repo.configuration(self.db, purpose):
                continue  # A later sync never overwrites an operator's selected mapping or enable flag.
            candidates = [r for r in assets["templates"] if r["TemplateName"] == label
                          and r["AuditStatus"] == "AUDIT_STATE_PASS" and r["OuterTemplateType"] == 0
                          and r["SignatureName"] in approved_signs]
            if len(candidates) != 1:
                continue
            template = candidates[0]
            variables = set(re.findall(r"\$\{([A-Za-z][A-Za-z0-9_]*)\}", template["TemplateContent"] or ""))
            if variables != {"code"}:
                continue
            self.configure(purpose, SMSTemplateInput(sign_name=template["SignatureName"],
                template_code=template["TemplateCode"], reason="首次同步按已审核模板名称匹配业务用途"))
            configured.append(purpose)
        self.audit("SMS_ASSETS_SYNCED", "default", reason)
        return {**self.view(), "initialized_purposes": configured}

    def configure(self, purpose, data):
        require(purpose in PURPOSES, "SMS_PURPOSE_INVALID", "短信业务用途不存在", 404)
        self.channel(lock=True)
        self.check(data)
        previous = repo.configuration(self.db, purpose)
        row = SMSTemplateConfig(purpose=purpose, version=previous.version + 1 if previous else 1,
                                created_by=self.admin.id, **data.model_dump())
        self.db.add(row)
        self.db.flush()
        self.audit("SMS_TEMPLATE_CONFIGURED", row.id, data.reason)
        return self.config_view(row)

    def enable(self, enabled, reason):
        row = self.channel(lock=True)
        if enabled:
            require(self.rt.settings.sms_mode != "disabled", "SMS_DISABLED", "后端已禁用短信，请先设置SMS_MODE=managed", 503)
            require(self.rt.settings.sms_aliyun_access_key_id and self.rt.settings.sms_aliyun_access_key_secret,
                    "SMS_NOT_CONFIGURED", "后端短信专用密钥尚未配置", 503)
            current = repo.configurations(self.db)
            require(current, "SMS_NOT_CONFIGURED", "请先同步和配置业务模板", 409)
            for config in current:
                if config.enabled:
                    self.check(config)
            require(any(r.enabled for r in current), "SMS_NOT_CONFIGURED", "请至少启用一种短信业务用途", 409)
        row.enabled, row.updated_by = enabled, self.admin.id
        self.audit("SMS_CHANNEL_ENABLED" if enabled else "SMS_CHANNEL_DISABLED", "default", reason)
        self.db.flush()
        return self.view()

    def delivery_settings(self, purpose):
        require(self.rt.settings.sms_mode != "disabled", "SMS_DISABLED", "短信服务暂未启用", 503)
        require(self.rt.settings.sms_aliyun_access_key_id and self.rt.settings.sms_aliyun_access_key_secret,
                "SMS_NOT_CONFIGURED", "后端短信专用密钥尚未配置", 503)
        require(self.channel().enabled, "SMS_DISABLED", "短信服务暂未启用", 503)
        row = repo.configuration(self.db, purpose)
        require(row and row.enabled, "SMS_PURPOSE_DISABLED", "当前短信业务暂未启用", 503)
        self.check(row)
        return row, self.rt.settings.model_copy(update={"sms_mode": "aliyun", "sms_sign_name": row.sign_name,
            "sms_template_code": row.template_code, "sms_code_variable": row.code_variable,
            "sms_template_params": row.template_params})

    def records(self, page=1, page_size=20):
        rows, total = repo.records(self.db, page, page_size)
        items = []
        for row in rows:
            phone = self.rt.security.decrypt(row.phone_encrypted) if row.phone_encrypted else ""
            items.append({"id": row.id, "purpose": row.purpose, "purpose_label": PURPOSES[row.purpose],
                          "phone": phone[:3] + "****" + phone[-4:] if phone else "[已删除]",
                          "status": row.status, "attempts": row.attempts, "config_id": row.config_id,
                          "biz_id": row.biz_id, "error_code": row.error_code, "created_at": row.created_at,
                          "used_at": row.used_at})
        return {"items": items, "total": total, "page": page, "page_size": page_size}
