import hashlib
from contextlib import contextmanager

import httpx
import pytest
from sqlalchemy import select

from app.core.errors import BusinessError
from app.db import question_collection_repository as repo
from app.modules.question_bank import QuestionBankService
from app.modules.question_collection import QuestionCollectionService
from app.modules.question_language import is_chinese_question
from app.providers.github_questions import GitQuestionRepository
from tests.test_question_bank import source_payload


@pytest.mark.parametrize("prompt", ["Redis 的 RDB 和 AOF 有什么区别？", "请解释 Transformer 的 self-attention 机制", "C++中虚函数是如何实现的？", "TCP和UDP的区别？"])
def test_chinese_prompt_allows_technical_identifiers(prompt):
    assert is_chinese_question(prompt)


@pytest.mark.parametrize("prompt", ["What is a database transaction?", "Explain how transactions guarantee data consistency.", "How does Redis work? 请用中文回答。", "Redis cache implementation", "2026-11-18"])
def test_english_prompts_are_filtered(prompt):
    assert not is_chinese_question(prompt)


def test_collection_filters_english_preserves_review_and_stops_at_distinct_goal(client, monkeypatch):
    rt = client.app.state.runtime
    with rt.db.session() as db:
        bank = QuestionBankService(db, chinese_only=False)
        source = bank.add_source(source_payload(include_json={"company_labels":["阿里巴巴"]}))
        bank._github_license = lambda _: "MIT"
        bank._github_records = lambda _: ([{"path":"阿里面经.md","url":"https://github.com/example/questions.md", "text":"### Q1: Redis缓存穿透应该如何治理？\n### Q2: How does Redis handle cache misses?"}],{})
        bank.crawl_source(source,"MANUAL")
        db.execute(bank.items.update().values(review_status="APPROVED"))
    service = QuestionCollectionService(rt)
    service.configure(target=2,interval=300,discover=False)
    snapshot = service.restrict_english()
    assert len(snapshot) == 1 and snapshot[0]["language"] == "en"
    with rt.db.session() as db:
        row = db.execute(select(bank.items).where(bank.items.c.id == snapshot[0]["id"])).mappings().one()
        assert row["status"] == "RESTRICTED" and row["review_status"] == "APPROVED"
    actual = QuestionBankService.crawl_source
    def crawl(bank, source, trigger):
        source = {**source,"include_json":{"company_labels":["阿里巴巴"]}}
        bank._github_license = lambda _: "MIT"
        bank._github_records = lambda _: ([{"path":"阿里面经.md","url":"https://github.com/example/questions.md", "text":"### Q1: MySQL如何实现事务隔离？\n### Q2: What is MySQL transaction isolation?"}],{})
        return actual(bank,source,trigger)
    monkeypatch.setattr(QuestionBankService,"crawl_source",crawl)
    result = service.run_cycle(force=True)
    assert result["status"] == "TARGET_REACHED" and result["current_count"] == 2
    assert result["filtered_english_count"] == 1 and result["created_count"] == 1
    assert not service.status()["enabled"]
    assert service.run_cycle(force=True)["status"] == "DISABLED"
    with rt.db.session() as db:
        assert repo.valid_count(db,repo.COMPANY_CODES) == 2


def test_git_snapshot_keeps_cursor_and_checks_license_without_executing_repo_code():
    provider = GitQuestionRepository.__new__(GitQuestionRepository)
    license_text = b"MIT License\nPermission is hereby granted, free of charge. THE SOFTWARE IS PROVIDED AS IS."
    first = "### Redis缓存穿透如何处理？".encode()
    second = "### MySQL事务隔离如何实现？".encode()
    def sha(body):
        return hashlib.sha1(b"blob "+str(len(body)).encode()+b"\0"+body).hexdigest()
    provider.files = {"LICENSE":sha(license_text),"已有.md":sha(first),"阿里面经.md":sha(second)}
    provider.source = {"owner":"example","repo":"questions","include_json":{"include":["*.md"]},"cursor_json":{"files":{"已有.md":sha(first)}}}
    provider.revision = "test-revision"
    bodies = {"LICENSE":license_text,"已有.md":first,"阿里面经.md":second}
    provider._read = lambda path:bodies[path]
    assert provider.license() == "MIT"
    records,cursor = provider.records()
    assert len(records) == 1 and records[0]["path"] == "阿里面经.md"
    assert cursor["files"] == {"已有.md":sha(first),"阿里面经.md":sha(second)}
    provider.source["cursor_json"] = cursor
    assert provider.records()[0] == []


def test_public_document_retries_interrupted_stream_and_preserves_proxy_resolution(monkeypatch):
    raw = "### Redis 的 RDB 与 AOF 有什么区别？".encode()
    provider = GitQuestionRepository.__new__(GitQuestionRepository)
    provider.source = {"owner":"example", "repo":"interview"}
    provider.revision = "test-revision"
    provider.files = {"问题.md":hashlib.sha1(b"blob " + str(len(raw)).encode() + b"\0" + raw).hexdigest()}
    attempts = []

    class PublicClient:
        def __init__(self, **kwargs):
            assert "transport" not in kwargs  # Default client resolves local system/env proxies.

        def __enter__(self):
            return self

        def __exit__(self, *args):
            return False

        @contextmanager
        def stream(self, method, url, headers=None):
            attempts.append(url)
            if len(attempts) == 1:
                raise httpx.ReadError("connection reset")
            yield httpx.Response(200, content=raw, request=httpx.Request(method, url))

    monkeypatch.setattr(httpx, "Client", PublicClient)
    monkeypatch.setattr("app.providers.github_questions.time.sleep", lambda _: None)
    assert provider._read("问题.md") == raw
    assert len(attempts) == 2
    assert attempts[0].startswith("https://raw.githubusercontent.com/")
    assert attempts[1].startswith("https://api.github.com/repos/example/interview/git/blobs/")


def test_git_snapshot_checkpoints_successful_files_when_another_download_is_interrupted():
    provider = GitQuestionRepository.__new__(GitQuestionRepository)
    provider.files = {"公司面经.md":"good-sha", "暂时中断.md":"retry-sha"}
    provider.source = {"owner":"example","repo":"interview","include_json":{},"cursor_json":{}}
    provider.revision = "revision"

    def read(path):
        if path == "暂时中断.md":
            raise httpx.ReadError("connection reset")
        return "### 阿里面试：Redis 如何处理缓存雪崩？".encode()

    provider._read = read
    records, cursor = provider.records()
    assert len(records) == 1
    assert cursor["files"] == {"公司面经.md":"good-sha"}
    assert len(cursor["fetch_errors"]) == 1


def test_goal_reads_company_reports_before_unrelated_tutorials():
    provider = GitQuestionRepository.__new__(GitQuestionRepository)
    provider.files = {"教程/第一章.md":"tutorial", "README.md":"index", "阿里面经/第一章.md":"company"}
    provider.source = {"owner":"example", "repo":"interview", "cursor_json":{}, "include_json":{
        "require_company":True, "max_files_per_run":1,
        "company_path_rules":[{"pattern":"阿里", "companies":["阿里巴巴"]}]}}
    provider.revision = "revision"
    read = []
    provider._read = lambda path: read.append(path) or "### Redis缓存穿透如何解决？".encode()
    records, cursor = provider.records()
    assert records[0]["path"] == "阿里面经/第一章.md"
    assert read == ["阿里面经/第一章.md"]
    provider.source["cursor_json"] = cursor
    provider.records()
    assert read == ["阿里面经/第一章.md", "README.md"]


def test_public_blob_cache_is_validated_before_reuse(tmp_path, monkeypatch):
    raw = "完整公开面试题".encode()
    expected = hashlib.sha1(b"blob "+str(len(raw)).encode()+b"\0"+raw).hexdigest()
    provider = GitQuestionRepository.__new__(GitQuestionRepository)
    provider.source = {"owner":"example", "repo":"interview"}
    provider.path = tmp_path / "repository.git"
    provider.files = {"README.md":expected}
    folder = tmp_path / "repository.documents"
    folder.mkdir()
    (folder / expected).write_bytes(raw)
    monkeypatch.setattr(httpx, "Client", lambda **_: pytest.fail("Valid public cache should not use the network"))
    assert provider._read("README.md") == raw


def test_git_outage_can_resume_unread_files_from_an_existing_snapshot(tmp_path, monkeypatch):
    url = "https://github.com/example/interview"
    (tmp_path / (hashlib.sha256(url.encode()).hexdigest()+".git")).mkdir()

    def run(self, *args, **kwargs):
        if args[0] == "fetch":
            raise BusinessError("QUESTION_SOURCE_UNAVAILABLE", "temporary outage", 503)
        if args == ("rev-parse", "HEAD"):
            return b"existing-verified-revision\n"
        assert args[0] == "ls-tree"
        return b"100644 blob abc123\tREADME.md\0"

    monkeypatch.setattr(GitQuestionRepository, "_run", run)
    provider = GitQuestionRepository({"owner":"example", "repo":"interview", "source_url":url,
        "branch":"main", "include_json":{}, "cursor_json":{}}, tmp_path)
    assert provider.revision == "existing-verified-revision"
    assert provider.files == {"README.md":"abc123"}
    assert provider.snapshot_note
