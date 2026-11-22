"""Conservative prompt and company-context checks for automatically discovered sources."""

import re


def company_context(value):
    # Product documentation is not evidence that the employer asked this question.
    return re.sub(r"spring[- _/]*cloud[- _/]*alibaba", "spring-cloud", value, flags=re.I)


def is_interview_prompt(value):
    text = re.sub(r"[*_`]", "", value).strip()
    if any(text.count(left) != text.count(right) for left,right in (("（","）"),("「","」"),("“","”"))):
        return False
    if re.match(r"(?:只复述|没有说明|没有展开|回答要|收束[：:]|下班可能|评论|楼主|作者|帖型[：:])",text):
        return False
    if re.search(r"——考|标准思路\s*=|面试官(?:不满足|真的)|原话|未中的论文",text):
        return False
    if re.search(r"^[^：:？?]{0,40}(?:[二三四五六七八九十]|[2-9]\d*)\s*(?:连问|连|问|题)[^：:？?]{0,20}[:：]",text):
        return False
    if re.search(r"全文\s*\d+\s*字|备忘录体|经验贴[（(].*(?:赞|图)|面经合集", text):
        return False
    if re.search(r"(?:面|面经)[^：:？?]{0,30}(?:直录|总结|概述)[^：:？?]*[:：]|^[一二三四五六七八九十\d]+轮\s*HR\s*面.*[:：]", text, re.I):
        return False
    if re.search(r"(?:一面|二面|三面|认知关).*[一二三四五六七八九十\d]+\s*[问题][：:]", text):
        return False
    if re.search(r"(?:什么是|如何|为什么|怎么|为什)\s*$", text):
        return False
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
    if re.match(r"(?:请|简述|解释|描述|设计|实现|手写|证明|计算(?!机)|给定|介绍|说一下|说一说|谈谈|谈一谈|对比)", text):
        return True
    if re.search(r"如何|为什么|什么是|怎么|哪些|有没有", text):
        return True
    return bool(re.search(r"(?:区别|原理|对比|介绍|关系|特点|理解|流程|机制|实现|保证)(?:[。！.!]?)(?:[（(].*[)）])?$", text))


def is_publishable_prompt(value, path="", require_company=False):
    if require_company and re.search(r"(?:^|/)(?:tools|教程)(?:/|$)",path,re.I) and not re.search(r"面经|面试|interview",path,re.I):
        return False
    return is_interview_prompt(value)
