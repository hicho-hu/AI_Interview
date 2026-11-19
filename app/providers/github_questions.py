"""Read public Git trees without spending a REST API request for every polling pass."""

import fcntl
import hashlib
import os
import re
import subprocess
import time
from pathlib import Path
from urllib.parse import quote

import httpx

from app.core.errors import BusinessError, require
from app.modules.question_quality import company_context


class GitQuestionRepository:
    def __init__(self, source, cache_root, github_token=""):
        self.source = source
        self.github_token = github_token
        require(re.fullmatch(r"[A-Za-z0-9_.-]+", source["owner"] or "") and
                re.fullmatch(r"[A-Za-z0-9_.-]+", source["repo"] or ""),
                "QUESTION_SOURCE_INVALID", "公开仓库标识无效", 422)
        root = Path(cache_root)
        root.mkdir(parents=True, exist_ok=True)
        key = hashlib.sha256(source["source_url"].encode()).hexdigest()
        self.path = root / (key + ".git")
        try:
            with (root / (key + ".lock")).open("a") as lock:
                fcntl.flock(lock, fcntl.LOCK_EX)
                if not self.path.exists():
                    command = ["clone", "--bare", "--filter=blob:none", "--depth=1", "--single-branch"]
                    if source.get("branch"):
                        command += ["--branch", source["branch"]]
                    self._run(*command, source["source_url"].rstrip("/") + ".git", str(self.path), bare=False)
                    self.revision = self._run("rev-parse", "HEAD").strip().decode()
                else:
                    try:
                        self._run("fetch", "--depth=1", "--no-tags", "origin", source.get("branch") or "HEAD")
                        self.revision = self._run("rev-parse", "FETCH_HEAD").strip().decode()
                    except BusinessError:
                        self.revision = self._run("rev-parse", "HEAD").strip().decode()
                        self.snapshot_note = "Git更新暂不可用，本轮继续读取已有固定版本快照"
                tree = self._run("ls-tree", "-rz", "--full-tree", self.revision)
        except BusinessError as exc:
            if exc.code != "QUESTION_SOURCE_UNAVAILABLE":
                raise
            self._api_snapshot()
            return
        self.files = {}
        for entry in tree.split(b"\0"):
            if not entry:
                continue
            metadata, path = entry.split(b"\t", 1)
            mode, kind, sha = metadata.split()
            if kind == b"blob" and mode in (b"100644", b"100755"):
                self.files[path.decode("utf-8", errors="replace")] = sha.decode()

    def _api_snapshot(self):
        """Git smart-HTTP can fail while the public REST tree endpoint still works."""
        source = self.source
        headers = {"Accept": "application/vnd.github+json"}
        if self.github_token:
            headers["Authorization"] = f"Bearer {self.github_token}"
        base = f"https://api.github.com/repos/{source['owner']}/{source['repo']}"
        with httpx.Client(timeout=httpx.Timeout(20, connect=8), follow_redirects=False) as client:
            response = client.get(base + "/commits/" + quote(source.get("branch") or "HEAD", safe=""), headers=headers)
            response.raise_for_status()
            commit = response.json()
            revision = commit.get("sha", "")
            tree_sha = (commit.get("commit") or {}).get("tree", {}).get("sha", "")
            require(re.fullmatch(r"[a-f0-9]{40}", revision) and re.fullmatch(r"[a-f0-9]{40}", tree_sha),
                    "QUESTION_SOURCE_UNAVAILABLE", "公开仓库提交信息不完整", 503)
            response = client.get(base + "/git/trees/" + tree_sha + "?recursive=1", headers=headers)
            response.raise_for_status()
            data = response.json()
        require(not data.get("truncated") and data.get("sha") == tree_sha,
                "QUESTION_SOURCE_UNAVAILABLE", "公开仓库目录不完整，等待下一轮重试", 503)
        self.revision = revision
        self.files = {item["path"]: item["sha"] for item in data.get("tree", [])
                      if item.get("type") == "blob" and item.get("mode") in ("100644", "100755")
                      and re.fullmatch(r"[a-f0-9]{40}", item.get("sha", ""))}
        self.raw_unavailable = True
        self.snapshot_note = "Git同步暂不可用，本轮使用公开REST固定版本目录及校验后的blob"

    def _run(self, *args, bare=True):
        command = ["git", "-c", "core.hooksPath=/dev/null", "-c", "credential.helper=", "-c", "protocol.file.allow=never"]
        if bare:
            command += ["--git-dir=" + str(self.path)]
        try:
            result = subprocess.run(command + list(args), capture_output=True, timeout=60,
                                    env={**os.environ, "GIT_TERMINAL_PROMPT": "0"}, check=True)
        except (subprocess.SubprocessError, OSError) as exc:
            raise BusinessError("QUESTION_SOURCE_UNAVAILABLE", "公开来源同步暂时失败，后续轮次将重试", 503) from exc
        return result.stdout

    def _read(self, path):
        source = self.source
        expected = self.files[path]
        cached = None
        if hasattr(self, "path"):
            folder = self.path.parent / (self.path.stem + ".documents")
            folder.mkdir(exist_ok=True)
            cached = folder / expected
            if cached.is_file():
                with cached.open("rb") as handle:
                    body = handle.read(2 * 1024 * 1024 + 1)
                if len(body) <= 2 * 1024 * 1024 and hashlib.sha1(
                    b"blob " + str(len(body)).encode() + b"\0" + body
                ).hexdigest() == expected:
                    return body
        url = f"https://raw.githubusercontent.com/{source['owner']}/{source['repo']}/{self.revision}/{quote(path, safe='/')}"
        # Keep httpx's default proxy resolution (including macOS system proxy).
        # Supplying a custom transport disables that proxy resolution.
        with httpx.Client(timeout=httpx.Timeout(20, connect=8), follow_redirects=False) as client:
            for attempt in range(1 if getattr(self, "raw_unavailable", False) else 0, 3):
                try:
                    headers = {}
                    if attempt:
                        # The raw-content domain is unreliable on some local
                        # networks. Fetch the same pinned blob through the API.
                        url = f"https://api.github.com/repos/{source['owner']}/{source['repo']}/git/blobs/{self.files[path]}"
                        headers["Accept"] = "application/vnd.github.raw+json"
                        if getattr(self, "github_token", ""):
                            headers["Authorization"] = f"Bearer {self.github_token}"
                    with client.stream("GET", url, headers=headers) as response:
                        response.raise_for_status()
                        chunks, size = [], 0
                        for chunk in response.iter_bytes():
                            size += len(chunk)
                            if size > 2 * 1024 * 1024:
                                return None
                            chunks.append(chunk)
                    break
                except httpx.TransportError:
                    if attempt == 0:
                        self.raw_unavailable = True
                    if attempt == 2:
                        raise
                    time.sleep(0.5 * (attempt + 1))
        raw = b"".join(chunks)
        actual = hashlib.sha1(b"blob " + str(len(raw)).encode() + b"\0" + raw).hexdigest()
        require(actual == self.files[path], "QUESTION_SOURCE_CHANGED", "公开文档版本校验失败", 409)
        if cached:
            # A partial write is harmless: every cache read validates the blob.
            cached.write_bytes(raw)
        return raw

    def license(self):
        for path in self.files:
            if "/" in path or path.casefold() not in ("license", "license.md", "license.txt", "copying"):
                continue
            raw = self._read(path)
            text = raw.decode("utf-8", errors="replace").casefold() if raw else ""
            if "permission is hereby granted, free of charge" in text and "the software is provided" in text:
                return "MIT"
            if "apache license" in text and "version 2.0" in text and "limitations under the license" in text:
                return "Apache-2.0"
            if "redistribution and use in source and binary forms" in text:
                return "BSD-3-Clause" if "neither the name" in text else "BSD-2-Clause"
            if "permission to use, copy, modify, and/or distribute" in text:
                return "ISC"
        return "UNKNOWN"

    def records(self):
        options = self.source["include_json"] or {}
        include, exclude = options.get("include", ["*.md"]), options.get("exclude", [])
        previous = (self.source["cursor_json"] or {}).get("files", {})
        current = {path: sha for path, sha in previous.items() if path in self.files}
        records, oversized, errors = [], [], []
        limit = max(1, min(100, int(options.get("max_files_per_run", 40))))
        rules = options.get("company_path_rules", [])

        def company_path(path):
            return any(re.search(rule["pattern"], company_context(path)) for rule in rules)

        files = list(self.files.items())
        if options.get("require_company") and not options.get("company_labels"):
            # Spend the bounded batch on company reports and index documents,
            # rather than thousands of unrelated tutorials in a broad repo.
            files = [(path, sha) for path, sha in files if company_path(path) or re.search(
                r"readme|index|面经|面试|公司|interview", path.rsplit("/", 1)[-1], re.I)]
            files.sort(key=lambda value: (not company_path(value[0]), value[0]))
        for path, sha in files:
            if not any(re.search(pattern.replace("*", ".*"), path) for pattern in include):
                continue
            if any(re.search(pattern.replace("*", ".*"), path) for pattern in exclude):
                continue
            if path.rsplit("/", 1)[-1].casefold() in ("license", "license.md", "license.txt", "notice", "notice.md"):
                continue
            if previous.get(path) == sha:
                continue
            try:
                raw = self._read(path)
            except (httpx.TransportError, httpx.HTTPStatusError) as exc:
                errors.append(f"{path}: {type(exc).__name__}")
                if len(errors) >= 3:
                    break
                continue
            current[path] = sha
            if raw is None:
                oversized.append(path)
                continue
            if b"\0" in raw:
                continue
            records.append({"text": raw.decode("utf-8", errors="replace"), "path": path, "revision": sha,
                            "url": f"https://github.com/{self.source['owner']}/{self.source['repo']}/blob/{self.revision}/{quote(path, safe='/')}"})
            if len(records) >= limit:
                break
        return records, {"tree_sha": self.revision, "files": current, "oversized_files": oversized,
                         "fetch_errors": errors, "snapshot_note":getattr(self, "snapshot_note", None)}
