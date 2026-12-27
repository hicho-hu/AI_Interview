import re
from typing import Literal, Optional

from pydantic import Field, field_validator, model_validator

from app.schemas.admin import Reason
from app.schemas.contracts import DTO

Purpose = Literal["REGISTER", "LOGIN", "BIND_PHONE", "CHANGE_PHONE", "RESET_PASSWORD"]


class SMSTemplateInput(Reason):
    sign_name: str = Field(min_length=1, max_length=50)
    template_code: str = Field(pattern=r"^SMS_[A-Za-z0-9]+$")
    code_variable: str = Field("code", pattern=r"^[A-Za-z][A-Za-z0-9_]{0,31}$")
    template_params: dict[str, str] = Field(default_factory=dict)
    ttl_seconds: int = Field(300, ge=60, le=300)
    enabled: bool = True

    @model_validator(mode="after")
    def code_not_static(self):
        if self.code_variable in self.template_params:
            raise ValueError("验证码变量不能放入固定模板参数")
        return self


class SMSChannelInput(Reason):
    enabled: bool


class PhoneInput(DTO):
    phone: str = Field(min_length=11, max_length=14)

    @field_validator("phone")
    @classmethod
    def mainland_phone(cls, value):
        value = re.sub(r"^\+86", "", value.strip())
        if not re.fullmatch(r"1[3-9][0-9]{9}", value):
            raise ValueError("请输入有效的中国大陆手机号")
        return value


class PublicSMSCode(PhoneInput):
    purpose: Literal["REGISTER", "LOGIN", "RESET_PASSWORD"]
    agreed: Literal[True]


class OwnerSMSCode(PhoneInput):
    purpose: Literal["BIND_PHONE", "CHANGE_PHONE"]
    phone_role: Literal["TARGET", "CURRENT"] = "TARGET"


class PhoneProof(PhoneInput):
    challenge_id: str = Field(min_length=1, max_length=36)
    code: str = Field(pattern=r"^[0-9]{6}$")


class PhoneLogin(PhoneProof):
    agreed: Literal[True]


class PhoneRegister(PhoneLogin):
    password: Optional[str] = Field(None, min_length=10, max_length=128)
    nickname: str = Field("面试练习者", min_length=1, max_length=80)
    invite_code: Optional[str] = Field(None, max_length=24)
    promotion_code: Optional[str] = Field(None, max_length=24)


class PhonePasswordLogin(PhoneInput):
    password: str = Field(min_length=1, max_length=128)
    agreed: Literal[True]


class PhonePasswordReset(PhoneProof):
    new_password: str = Field(min_length=10, max_length=128)


class PhoneBinding(PhoneProof):
    new_password: Optional[str] = Field(None, min_length=10, max_length=128)


class PhoneChange(PhoneProof):
    current_challenge_id: str = Field(min_length=1, max_length=36)
    current_code: str = Field(pattern=r"^[0-9]{6}$")
