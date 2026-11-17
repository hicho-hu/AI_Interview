"""Frozen public company and position directory for revision i8d2f0a14637."""

from datetime import datetime, timezone
from uuid import NAMESPACE_URL, uuid5

COMPANY_DATA = (
    (
        "ALIBABA",
        "阿里巴巴",
        "阿里巴巴集团",
        ["阿里", "Alibaba"],
        "https://www.alibabagroup.com/",
        "电子商务与云计算",
        "公司资料与公开面经关联题目入口。",
    ),
    (
        "TENCENT",
        "腾讯",
        "腾讯",
        ["Tencent"],
        "https://www.tencent.com/zh-cn/",
        "互联网服务与科技",
        "公司资料与公开面经关联题目入口。",
    ),
    (
        "BYTEDANCE",
        "字节跳动",
        "字节跳动",
        ["字节", "头条", "今日头条", "ByteDance"],
        "https://www.bytedance.com/",
        "互联网服务与科技",
        "公司资料与公开面经关联题目入口；头条为历史资料检索别名。",
    ),
    (
        "BAIDU",
        "百度",
        "百度",
        ["Baidu"],
        "https://home.baidu.com/",
        "人工智能与互联网服务",
        "公司资料与公开面经关联题目入口。",
    ),
    (
        "JD",
        "京东",
        "京东集团",
        ["JD", "Jingdong"],
        "https://www.jd.com/",
        "零售与供应链科技",
        "公司资料与公开面经关联题目入口。",
    ),
    (
        "HUAWEI",
        "华为",
        "华为",
        ["Huawei"],
        "https://www.huawei.com/cn/",
        "信息与通信技术",
        "公司资料与公开面经关联题目入口；OD等用工类型应以来源标注为准。",
    ),
    (
        "MEITUAN",
        "美团",
        "美团",
        ["Meituan"],
        "https://www.meituan.com/",
        "生活服务与零售科技",
        "公司资料与公开面经关联题目入口。",
    ),
)
POSITION_DATA = (
    ("BACKEND_GENERAL", "通用后端开发", "BACKEND", "不依赖特定编程语言的数据库、网络及分布式工程题"),
    ("JAVA_BACKEND", "Java 后端开发", "BACKEND", "Java/JVM/Spring及通用后端题"),
    ("PYTHON_BACKEND", "Python 后端开发", "BACKEND", "Python/FastAPI/异步及通用后端题"),
    ("GO_BACKEND", "Go 后端开发", "BACKEND", "Go/并发及通用后端题"),
    ("FRONTEND", "前端开发", "FRONTEND", "JavaScript/TypeScript/浏览器及前端框架"),
    ("TEST_ENGINEER", "测试工程师", "TEST", "测试理论、自动化及质量保障"),
    ("TEST_LEAD", "测试负责人", "TEST", "测试架构、质量治理及团队管理"),
    ("AI_ALGORITHM", "AI 算法工程师", "AI", "机器学习、模型训练及算法评测"),
    ("AI_APPLICATION", "AI 应用工程师", "AI", "LLM/RAG/Agent及应用工程实践"),
    ("SRE", "运维 / SRE", "SRE", "运维、可靠性、监控及基础设施"),
    ("CPP_ENGINEER", "C / C++ 开发", "CPP", "C/C++、系统及内存管理"),
    ("GENERAL", "通用沟通与项目经历", "GENERAL", "跨岗位沟通、行为及项目经历题；不用于绕过技术题岗位过滤"),
)


def directory_id(kind, code):
    return str(uuid5(NAMESPACE_URL, f"ai-interview/{kind}/{code}"))


def company_rows():
    date = datetime(2026, 11, 18, tzinfo=timezone.utc)
    return [
        dict(
            id=directory_id("company", code),
            code=code,
            name=name,
            full_name=full,
            aliases_json=aliases,
            website_url=url,
            logo_url=None,
            industry=industry,
            description=description,
            status="ACTIVE",
            sort_order=index * 10,
            created_at=date,
            updated_at=date,
        )
        for index, (code, name, full, aliases, url, industry, description) in enumerate(COMPANY_DATA)
    ]


def position_rows():
    date = datetime(2026, 11, 18, tzinfo=timezone.utc)
    return [
        dict(
            id=directory_id("position", code),
            code=code,
            name=name,
            family=family,
            description=description,
            status="ACTIVE",
            sort_order=index * 10,
            created_at=date,
            updated_at=date,
        )
        for index, (code, name, family, description) in enumerate(POSITION_DATA)
    ]
