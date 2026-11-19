"""Reviewed public channel configurations; source permissions remain independently managed."""

from app.modules.question_bank import QuestionBankService
from app.schemas.admin import QuestionSourceCreate

COMPANIES = {
    "阿里巴巴": "阿里|alibaba|aliyun", "腾讯": "腾讯|tencent", "字节跳动": "字节|bytedance|byte_dance",
    "百度": "百度|baidu", "京东": "京东|jingdong", "华为": "华为|huawei", "美团": "美团|meituan",
}


def channel_configs():
    rules = [{"pattern": "(?i:" + pattern + ")", "companies": [name]} for name, pattern in COMPANIES.items()]
    return [
        dict(name="TesterHome·测试岗位面经索引", author_name="TesterHome及原帖作者", source_type="WEB",
             source_url="https://testerhome.com/topics", permission_status="METADATA_ONLY",
             license_type="UNKNOWN", commercial_allowed=False, attribution_required=True, enabled=True,
             include_json={"web_platform": "TESTERHOME", "company_path_rules": rules,
                           "index_urls": ["https://testerhome.com/topics", "https://testerhome.com/topics/node12",
                                          "https://testerhome.com/topics/node95"],
                           "position_codes": ["TEST_ENGINEER", "TEST_LEAD"],
                           "catalog_entries": [
                               {"title": "记一次阿里的面试经历（测试工程师）", "path": "/topics/16050",
                                "url": "https://testerhome.com/topics/16050", "company_labels": ["阿里巴巴"]},
                               {"title": "近两个月的求职面经总结（含字节风控测试，外包求职经历）", "path": "/topics/41969",
                                "url": "https://testerhome.com/topics/41969", "company_labels": ["字节跳动"]},
                           ]}),
        dict(name="牛客公开面经·公司来源索引", author_name="牛客及原帖作者", source_type="WEB",
             source_url="https://www.nowcoder.com/discuss", permission_status="METADATA_ONLY",
             license_type="UNKNOWN", commercial_allowed=False, attribution_required=True, enabled=True,
             include_json={"web_platform": "NOWCODER", "company_path_rules": rules,
                           "index_urls": ["https://www.nowcoder.com/creation/subject/04090a387d3d4d1f93435286ad64bac4",
                                          "https://www.nowcoder.com/discuss"],
                           "catalog_entries": [
                               {"title": "腾讯测试开发岗面经-02", "path": "/discuss/924820160567877632",
                                "url": "https://www.nowcoder.com/discuss/924820160567877632", "company_labels": ["腾讯"]},
                               {"title": "字节测试开发岗面经-08", "path": "/discuss/921586945690476544",
                                "url": "https://www.nowcoder.com/discuss/921586945690476544", "company_labels": ["字节跳动"]},
                           ]}),
        dict(name="小林coding·公司与岗位面经索引", author_name="小林coding", source_type="WEB",
             source_url="https://www.xiaolincoding.com/backend_interview/", permission_status="METADATA_ONLY",
             license_type="UNKNOWN", commercial_allowed=False, attribution_required=True, enabled=True,
             include_json={"web_platform": "XIAOLIN", "company_path_rules": rules,
                           "index_title_pattern": ".+", "index_urls": ["https://www.xiaolincoding.com/backend_interview/"]}),
        dict(name="测试开发面试知识点·verolls", author_name="verolls", source_type="GITHUB",
             source_url="https://github.com/verolls/SDET_interview", branch="main", permission_status="OPEN_LICENSE",
             license_type="MIT", commercial_allowed=True, attribution_required=True, enabled=True,
             include_json={"transport": "git", "require_company": False, "job_families": ["TEST"],
                           "position_codes": ["TEST_ENGINEER", "TEST_LEAD"],
                           "include": ["docs/测试开发常用知识点.md", "docs/Selenium常用知识点.md", "docs/TestNG常用知识点.md"],
                           "strict_question_hints": True, "question_min_length": 8,
                           "question_patterns": [r"^\s*#{2,4}\s+(.+)$"], "max_files_per_run": 3}),
    ]


def setup_channels(db):
    bank = QuestionBankService(db)
    existing = {source["source_url"]: source for source in bank.list_sources()}
    changes = []
    for config in channel_configs():
        source = existing.get(config["source_url"])
        if source:
            # Preserve authorization, enable/disable choices and manually maintained options.
            options = {**(source["include_json"] or {}), **config["include_json"]}
            entries = [*(source["include_json"] or {}).get("catalog_entries", []),
                       *config["include_json"].get("catalog_entries", [])]
            if entries:
                options["catalog_entries"] = list({entry["url"]: entry for entry in entries}.values())
            source = bank.update_source(source["id"], {"include_json": options})
        else:
            source = bank.add_source(QuestionSourceCreate(**config).model_dump())
        changes.append(source)
    return changes
