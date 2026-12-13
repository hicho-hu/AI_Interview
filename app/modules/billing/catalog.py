"""Default price book: one-time training credits plus explicitly timed VIP access."""

from copy import deepcopy

CATALOG_RELEASE = "20261213-starter-trial-v1"
DEFAULT_PRODUCTS = {
    "SINGLE": {
        "name": "单次补充包",
        "kind": "SINGLE",
        "amount_minor": 990,
        "original_minor": 990,
        "credits": 1,
        "interview_credits": None,
        "vip_days": 0,
        "validity_days": 30,
        "currency": "CNY",
        "description": "1次通用模拟面试，可任选文字、语音或视频；次数一次性到账、长期有效；不含VIP。",
    },
    "STARTER_TRIAL": {
        "name": "新手体验包",
        "kind": "PACK",
        "amount_minor": 990,
        "original_minor": 990,
        "credits": 3,
        "interview_credits": {"TEXT": 1, "VOICE": 1, "VIDEO": 1},
        "vip_days": 1,
        "validity_days": 1,
        "currency": "CNY",
        "new_user_only": True,
        "new_user_window_days": 7,
        "description": "仅注册7天内且从未成功支付的用户首单可购，与其他新手套餐共享首购资格，退款不恢复资格。含1天VIP及文字、语音、视频各1次。次数一次性到账、长期有效，不自动续费。",
    },
    "STARTER": {
        "name": "新手7天启航包",
        "kind": "PACK",
        "amount_minor": 1990,
        "original_minor": 1990,
        "credits": 3,
        "interview_credits": {"TEXT": 1, "VOICE": 1, "VIDEO": 1},
        "vip_days": 7,
        "validity_days": 7,
        "currency": "CNY",
        "new_user_only": True,
        "new_user_window_days": 7,
        "description": "仅注册7天内且从未成功支付的用户首单可购，退款不恢复资格。含7天VIP及文字、语音、视频各1次。次数一次性到账、长期有效，不自动续费。",
    },
    "PACK_10": {
        "name": "30天求职冲刺包",
        "kind": "MONTH",
        "amount_minor": 5990,
        "original_minor": 5990,
        "credits": 10,
        "interview_credits": {"TEXT": 4, "VOICE": 4, "VIDEO": 2},
        "vip_days": 30,
        "validity_days": 30,
        "currency": "CNY",
        "description": "30天VIP全库真题实操，加10次模拟面试（文字4、语音4、视频2）。次数一次性到账、长期有效，不按月补发。可重复购买，不自动续费。",
    },
    "MONTHLY": {
        "name": "90天求职进阶包",
        "kind": "QUARTER",
        "amount_minor": 12900,
        "original_minor": 12900,
        "credits": 20,
        "interview_credits": {"TEXT": 8, "VOICE": 8, "VIDEO": 4},
        "vip_days": 90,
        "validity_days": 90,
        "currency": "CNY",
        "description": "90天VIP全库真题实操，加20次模拟面试（文字8、语音8、视频4）。次数一次性到账、长期有效，不按月补发。可重复购买，不自动续费。",
    },
    "VIP_MONTHLY": {
        "name": "真题VIP月卡",
        "kind": "MONTH",
        "amount_minor": 2990,
        "original_minor": 2990,
        "credits": 0,
        "interview_credits": {"TEXT": 0, "VOICE": 0, "VIDEO": 0},
        "vip_days": 30,
        "validity_days": 30,
        "currency": "CNY",
        "description": "30天VIP，解锁全部已发布大厂真题、AI追问、复盘与讲解；不含模拟面试次数。不自动续费。",
    },
}


def default_catalog():
    return [
        {"code": code, "version": 0, "new_user_only": False, "new_user_window_days": 7, **deepcopy(values)}
        for code, values in DEFAULT_PRODUCTS.items()
    ]


def product_inputs():
    from app.schemas.admin import ProductInput

    return [
        ProductInput(
            code=code,
            **{
                "new_user_only": False,
                "new_user_window_days": 7,
                **{key: value for key, value in values.items() if key != "currency"},
            },
            reason=f"权益组合改版 {CATALOG_RELEASE}：按求职阶段组合训练与VIP",
        )
        for code, values in DEFAULT_PRODUCTS.items()
    ]
