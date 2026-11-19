import os
import subprocess
from pathlib import Path

import httpx
import pytest
from sqlalchemy import select

from app.core.errors import BusinessError
from app.db import question_collection_repository as collection
from app.modules.question_bank import QuestionBankService
from app.modules.question_channels import channel_configs, setup_channels
from app.modules.question_collection import QuestionCollectionService
from app.modules.question_positions import question_positions, recruitment_positions
from app.providers.github_questions import GitQuestionRepository
from app.providers.web_question_indexes import PublicQuestionIndexes
from tests.test_question_bank import source_payload


def index_source(**options):
    return {"source_url": "https://testerhome.com/topics", "cursor_json": {}, "include_json": {
        "web_platform": "TESTERHOME", "company_path_rules": [{"pattern": "腾讯", "companies": ["腾讯"]}],
        **options}}


def test_public_index_keeps_only_article_titles_and_canonical_urls():
    provider = PublicQuestionIndexes(index_source())
    html = '''<a href="/topics/123?locale=en#reply1" title="腾讯 SDET 面经">腾讯</a>
    <a href="https://testerhome.com/topics/123#reply2">腾讯 SDET 面经</a>
    <a href="/topics/456">腾讯测试招聘和面试</a>
    <a href="/topics/789">自动化测试工具介绍</a>
    <a href="/topics/789#reply1">面试</a>
    <a href="https://evil.example/topics/100">腾讯面经</a>
    <a href="https://testerhome.com@127.0.0.1/topics/101">腾讯面经</a>'''
    records = provider.parse(html, provider.source["source_url"])
    assert records[0] == {"path": "/topics/123", "url": "https://testerhome.com/topics/123",
                          "title": "腾讯 SDET 面经", "company_labels": ["腾讯"]}
    assert len(records) == 2
    assert not any("text" in record for record in records)


@pytest.mark.parametrize("url", ["http://testerhome.com/topics", "https://127.0.0.1/topics",
                                "https://testerhome.com:8000/topics", "https://user@testerhome.com/topics"])
def test_public_index_rejects_unregistered_hosts_and_credentials(url):
    with pytest.raises(BusinessError):
        PublicQuestionIndexes(index_source()).validate_url(url)


def test_index_redirect_cannot_reach_private_or_external_hosts(monkeypatch):
    requested = []

    def respond(request):
        requested.append(str(request.url))
        return httpx.Response(302, headers={"location": "https://127.0.0.1/private"})

    actual = httpx.Client
    monkeypatch.setattr(httpx, "Client", lambda **kwargs: actual(transport=httpx.MockTransport(respond), **kwargs))
    with pytest.raises(BusinessError):
        PublicQuestionIndexes(index_source()).fetch("https://testerhome.com/topics")
    assert requested == ["https://testerhome.com/topics"]


def test_index_rotates_pages_and_reports_fetch_failures_without_losing_seeds(monkeypatch):
    source = index_source(index_urls=["https://testerhome.com/topics?page="+str(n) for n in range(3)])
    provider = PublicQuestionIndexes(source)
    calls = []

    def fetch(url):
        calls.append(url)
        if "page=0" in url:
            raise httpx.ReadTimeout("unavailable")
        return '<a href="/topics/123">腾讯测试面经</a>'

    monkeypatch.setattr(provider, "fetch", fetch)
    records, cursor = provider.records()
    assert len(records) == 1 and len(cursor["fetch_errors"]) == 1
    source["cursor_json"] = cursor
    provider.records()
    assert calls[2].endswith("page=2")


@pytest.mark.parametrize("title,code", [("Java测开", "TEST_ENGINEER"), ("SDET Engineer", "TEST_ENGINEER"),
                                      ("测试开发负责人", "TEST_LEAD"), ("Quality Assurance Manager", "TEST_LEAD"),
                                      ("Test Development Engineer", "TEST_ENGINEER")])
def test_testing_role_evidence_precedes_programming_languages(title, code):
    assert recruitment_positions(title) == [code]
    assert question_positions("Python和Java的垃圾回收机制有哪些区别？", title+"面经.md", {}) == [code]


def test_testing_topics_are_not_swallowed_by_language_classifiers():
    assert question_positions("如何使用Python和pytest实现接口自动化测试？", "questions.md", {}) == ["TEST_ENGINEER", "TEST_LEAD"]
    assert question_positions("Java的内存模型有哪些特性？", "questions.md", {}) == ["JAVA_BACKEND"]


def test_web_metadata_is_scheduled_without_counting_it_as_questions(client, monkeypatch):
    rt = client.app.state.runtime
    config = channel_configs()[0]
    monkeypatch.setattr(PublicQuestionIndexes, "fetch", lambda *_: '<a href="/topics/13579">腾讯测开面经</a>')
    with rt.db.session() as db:
        bank = QuestionBankService(db)
        source = bank.add_source(config | {"branch": None})
        assert [s["id"] for s in collection.next_sources(db, 3, metadata=True)] == [source["id"]]
        assert collection.next_sources(db, 3) == []
    service = QuestionCollectionService(rt)
    service.configure(discover=False)
    result = service.run_cycle(force=True)
    assert result["indexed_count"] == 3 and result["created_count"] == result["current_count"] == 0
    second = service.run_cycle(force=True)
    assert second["indexed_count"] == 0
    with rt.db.session() as db:
        assert QuestionBankService(db).list_items() == []


def test_setup_preserves_permissions_and_has_no_duplicate_sources(client):
    rt = client.app.state.runtime
    with rt.db.session() as db:
        sources = setup_channels(db)
        bank = QuestionBankService(db)
        bank.update_source(sources[0]["id"], {"permission_status": "PENDING", "enabled": False})
        again = setup_channels(db)
        assert len(bank.list_sources()) == len(sources)
        assert again[0]["permission_status"] == "PENDING" and not again[0]["enabled"]
    QuestionCollectionService(rt).configure(discover=False)
    with rt.db.session() as db:
        source = next(s for s in QuestionBankService(db).list_sources() if s["source_type"] == "GITHUB")
        assert source["include_json"]["require_company"] is False


def test_licensed_rss_retains_history_and_testing_context(client, monkeypatch):
    rt = client.app.state.runtime
    rss = b'''<rss><channel><item><guid>old</guid><title>Old</title><description>old</description></item>
      <item><guid>new</guid><title>Java SDET</title><link>https://example.com/new</link>
      <description>&lt;p&gt;Java\xe6\x8e\xa5\xe5\x8f\xa3\xe8\x87\xaa\xe5\x8a\xa8\xe5\x8c\x96\xe6\xb5\x8b\xe8\xaf\x95\xe5\xa6\x82\xe4\xbd\x95\xe8\xae\xbe\xe8\xae\xa1\xef\xbc\x9f&lt;/p&gt;</description>
      </item></channel></rss>'''
    monkeypatch.setattr(QuestionBankService, "_request", lambda *_: httpx.Response(200, content=rss))
    with rt.db.session() as db:
        bank = QuestionBankService(db)
        source = bank.add_source(source_payload(source_type="RSS", source_url="https://example.com/feed", include_json={}))
        bank.db.execute(bank.sources.update().where(bank.sources.c.id == source["id"]).values(cursor_json={"guids": ["old"]}))
        source = dict(db.execute(select(bank.sources).where(bank.sources.c.id == source["id"])).mappings().one())
        assert collection.next_sources(db, 3)[0]["id"] == source["id"]
        assert bank.crawl_source(source, "SCHEDULED")["created_count"] == 1
        source = dict(db.execute(select(bank.sources).where(bank.sources.c.id == source["id"])).mappings().one())
        assert source["cursor_json"]["guids"] == ["old", "new"]
        assert bank.crawl_source(source, "SCHEDULED")["scanned_count"] == 0
        assert bank.list_items()[0]["position_codes_json"] == ["TEST_ENGINEER"]


def test_git_transport_failure_reads_verified_public_api_tree(tmp_path, monkeypatch):
    def unavailable(*_args, **_kwargs):
        raise BusinessError("QUESTION_SOURCE_UNAVAILABLE", "git timeout", 503)

    monkeypatch.setattr(GitQuestionRepository, "_run", unavailable)
    actual = httpx.Client
    def respond(request):
        if "/commits/" in request.url.path:
            return httpx.Response(200, json={"sha": "d"*40, "commit": {"tree": {"sha": "a"*40}}})
        return httpx.Response(200, json={"sha": "a"*40, "tree": [
            {"type": "blob", "mode": "100644", "path": "测试面经.md", "sha": "b"*40},
            {"type": "blob", "mode": "120000", "path": "symlink", "sha": "c"*40}]})

    transport = httpx.MockTransport(respond)
    monkeypatch.setattr(httpx, "Client", lambda **kwargs: actual(transport=transport, **kwargs))
    source = {"owner": "example", "repo": "interview", "source_url": "https://github.com/example/interview",
              "branch": "main", "include_json": {}, "cursor_json": {}}
    provider = GitQuestionRepository(source, tmp_path)
    assert provider.revision == "d"*40 and provider.files == {"测试面经.md": "b"*40}
    assert provider.raw_unavailable and "REST" in provider.snapshot_note


def test_concurrent_source_crawl_skips_before_taking_foreign_key_locks(client):
    rt = client.app.state.runtime
    if rt.db.engine.dialect.name != "mysql":
        pytest.skip("Requires MySQL row locks")
    with rt.db.session() as db:
        source = QuestionBankService(db).add_source(source_payload())
    with rt.db.session() as owner:
        bank = QuestionBankService(owner)
        owner.execute(select(bank.sources.c.id).where(bank.sources.c.id == source["id"]).with_for_update()).first()
        with rt.db.session() as other:
            assert QuestionBankService(other).crawl_source(source, "MANUAL")["status"] == "ALREADY_RUNNING"


def test_testing_sql_snapshot_imports_twice_and_remaps_existing_source_ids(client):
    rt = client.app.state.runtime
    mysql = Path("/opt/local/lib/mysql8/bin/mysql")
    if rt.db.engine.dialect.name != "mysql" or not mysql.exists():
        pytest.skip("Requires local MySQL client and isolated MySQL fixture")
    with rt.db.session() as db:
        config = channel_configs()[3]
        existing = QuestionBankService(db).add_source(config | {"enabled": False})
    url = rt.db.engine.url
    sql = Path("docs/sql/backup_20261119/update_20261119_testing_channels_mysql.sql").read_text()
    command = [str(mysql), "-h", url.host, "-P", str(url.port or 3306), "-u", url.username, url.database]
    for _ in range(2):
        result = subprocess.run(command, input=sql, text=True, capture_output=True,
                                env={**os.environ, "MYSQL_PWD": url.password or ""})
        assert result.returncode == 0, result.stderr
    with rt.db.session() as db:
        bank = QuestionBankService(db)
        rows = bank.list_items(page_size=100)
        assert len(rows) == 78 and all(row["source_id"] == existing["id"] for row in rows)
        assert all(row["position_codes_json"] == ["TEST_ENGINEER", "TEST_LEAD"] for row in rows)
        assert all(row["company_labels_json"] == [] for row in rows)
        source = next(s for s in bank.list_sources() if s["id"] == existing["id"])
        assert not source["enabled"]
