import re
from typing import Optional

from pydantic import Field, field_validator, model_validator

from app.schemas.contracts import DTO


class AvatarInput(DTO):
    asset_id: Optional[str] = Field(None, min_length=1, max_length=36)
    system_avatar_key: Optional[str] = Field(None, pattern=r"^avatar-(0[1-9]|1[0-6])$")

    @model_validator(mode="after")
    def avatar_source(self):
        if (self.asset_id is None) == (self.system_avatar_key is None):
            raise ValueError("请选择一张系统头像或上传头像文件")
        return self


class ContactInput(DTO):
    phone: str = Field("", max_length=24, pattern=r"^(?:\+?[0-9](?:[0-9 ()-]{5,21}[0-9])?)?$")

    @field_validator("phone")
    @classmethod
    def phone_length(cls, value):
        value = value.strip()
        if value and not 7 <= len(re.sub(r"\D", "", value)) <= 15:
            raise ValueError("请输入有效联系手机号")
        return value
