"""Canonical public AI disclosure, independent of model-generated wording."""

AI_CONTENT_NOTICE = "本服务内容由AI生成"
AI_TRAINING_DISCLAIMER = (
    "本服务内容由AI生成。AI提问、参考作答、分析及评分仅供学习和面试训练参考，"
    "可能存在错误或偏差，请核验重要内容；不代表招聘方评价、录用概率或相关公司的官方结论。"
)


def disclose_ai_content(content):
    """Label existing public snapshots without rewriting historical records."""
    if content is None:
        return None
    value = dict(content)
    value["ai_notice"] = AI_CONTENT_NOTICE
    disclaimer = value.get("disclaimer") or AI_TRAINING_DISCLAIMER
    value["disclaimer"] = (
        disclaimer if AI_CONTENT_NOTICE in disclaimer else f"{AI_CONTENT_NOTICE}。{disclaimer}"
    )
    return value
