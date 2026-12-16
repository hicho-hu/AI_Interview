from typing import Literal, Optional

from pydantic import Field

from app.schemas.sms import PhoneInput, PhoneProof


class WeChatPhoneCode(PhoneInput):
    registration_ticket: str = Field(min_length=32, max_length=128)
    agreed: Literal[True]


class WeChatPhoneRegister(PhoneProof):
    registration_ticket: str = Field(min_length=32, max_length=128)
    agreed: Literal[True]
    policy_version: str = Field(min_length=1, max_length=32)
    nickname: str = Field("面试练习者", min_length=1, max_length=80)
    password: Optional[str] = Field(None, min_length=10, max_length=128)
    invite_code: Optional[str] = Field(None, max_length=24)
    promotion_code: Optional[str] = Field(None, max_length=24)
