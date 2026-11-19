"""Conservative prompt and company-context checks for automatically discovered sources."""

import re


def company_context(value):
    # Product documentation is not evidence that the employer asked this question.
    return re.sub(r"spring[- _/]*cloud[- _/]*alibaba", "spring-cloud", value, flags=re.I)


def is_interview_prompt(value):
    text = re.sub(r"[*_`]", "", value).strip()
    if re.match(r"(?:答案|参考答案|解答|整体偏好|职位详情|phase\s*\d)", text, re.I):
        return False
    if re.search(r"高频题(?:包括|涵盖)|业务场景(?:包括|如)|面试会(?:涉及|考察)|题量根据|占比上升|岗位.*侧重", text):
        return False
    if re.match(r"(?:后端|客户端|算法岗|游戏开发岗|数据开发/数仓|大数据/数仓)(?:[（(：:])", text):
        return False
    if re.match(r"(?:监控|配置)\s*[（(].*[)）]\s*[：:]", text):
        return False
    if re.match(r"(?:发起方会|我们可以|通过.+可以|首先需要)", text):
        return False
    if "？" in text or "?" in text:
        return True
    if re.match(r"(?:请|简述|解释|描述|设计|实现|手写|证明|计算|给定|介绍|说一下|说一说|谈谈|谈一谈|对比)", text):
        return True
    if re.search(r"如何|为什么|什么是|怎么|哪些|有没有", text):
        return True
    return bool(re.search(r"(?:区别|原理|对比|介绍|关系|特点|理解|流程|机制|实现|保证)(?:[。！.!]?)(?:[（(].*[)）])?$", text))
