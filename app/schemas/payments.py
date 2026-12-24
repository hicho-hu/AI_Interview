from datetime import datetime
from typing import Literal, Optional

from pydantic import BaseModel, Field, StrictInt, model_validator

from app.schemas.contracts import DTO


class WeChatPaymentInput(DTO):
    method: Literal["NATIVE", "JSAPI"] = "NATIVE"
    code: Optional[str] = Field(None, min_length=1, max_length=256, repr=False)

    @model_validator(mode="after")
    def require_code(self):
        if self.method == "JSAPI" and not self.code:
            raise ValueError("小程序支付须提供本次wx.login得到的code")
        if self.method == "NATIVE" and self.code:
            raise ValueError("网页扫码不接收微信登录code")
        return self


class WeChatAmount(BaseModel):
    total: StrictInt = Field(ge=1)
    currency: Literal["CNY"]


class WeChatPaymentResult(BaseModel):
    mchid: str = Field(min_length=1, max_length=32)
    appid: str = Field(min_length=1, max_length=80)
    out_trade_no: str = Field(pattern=r"^[A-Za-z0-9_-]{1,32}$")
    trade_state: Literal[
        "SUCCESS", "REFUND", "NOTPAY", "CLOSED", "REVOKED", "USERPAYING", "PAYERROR", "ACCEPT"
    ]
    amount: WeChatAmount
    transaction_id: Optional[str] = Field(None, min_length=1, max_length=64)
    success_time: Optional[datetime] = None
