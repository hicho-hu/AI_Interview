"""Bounded public directory readers; article bodies are never imported by this adapter."""

import re
from html.parser import HTMLParser
from urllib.parse import urljoin, urlsplit, urlunsplit

import httpx

from app.core.errors import require

HOSTS = {
    "TESTERHOME": {"testerhome.com", "www.testerhome.com"},
    "NOWCODER": {"www.nowcoder.com", "nowcoder.com"},
    "XIAOLIN": {"www.xiaolincoding.com", "xiaolincoding.com"},
}
ARTICLE_PATHS = {
    "TESTERHOME": r"/topics/\d+/?",
    "NOWCODER": r"/(?:discuss/\d+|feed/main/detail/[a-f0-9]+)/?",
    "XIAOLIN": r"/backend_interview/(?:internet_giants|telecommunication)/[^/]+\.html",
}


class DirectoryLinks(HTMLParser):
    def __init__(self):
        super().__init__(convert_charrefs=True)
        self.links, self.anchor, self.parts = [], None, []

    def handle_starttag(self, tag, attrs):
        attrs = dict(attrs)
        if tag == "a":
            self.anchor, self.parts = attrs, []

    def handle_data(self, data):
        if self.anchor is not None:
            self.parts.append(data)

    def handle_endtag(self, tag):
        if tag == "a" and self.anchor is not None:
            title = self.anchor.get("title") or " ".join(self.parts)
            self.links.append((self.anchor.get("href", ""), re.sub(r"\s+", " ", title).strip()))
            self.anchor, self.parts = None, []


class PublicQuestionIndexes:
    def __init__(self, source):
        self.source = source
        self.options = source.get("include_json") or {}
        self.platform = self.options.get("web_platform")
        require(self.platform in HOSTS, "QUESTION_SOURCE_INVALID", "未配置公开目录适配器", 422)

    def validate_url(self, url):
        parsed = urlsplit(url)
        require(parsed.scheme == "https" and parsed.hostname in HOSTS[self.platform]
                and parsed.port in (None, 443) and not parsed.username and not parsed.password,
                "QUESTION_SOURCE_INVALID", "目录只允许访问登记平台的公开 HTTPS 地址", 422)
        return url

    def fetch(self, url):
        # Redirect destinations are validated before each request, including cross-host redirects.
        with httpx.Client(timeout=httpx.Timeout(15), follow_redirects=False,
                          headers={"User-Agent": "AI-Interview-PublicIndex/1.0"}) as client:
            for _ in range(4):
                self.validate_url(url)
                with client.stream("GET", url) as response:
                    if response.is_redirect:
                        url = urljoin(url, response.headers.get("location", ""))
                        continue
                    response.raise_for_status()
                    require("html" in response.headers.get("content-type", ""),
                            "QUESTION_SOURCE_INVALID", "目录响应不是 HTML", 422)
                    content = bytearray()
                    for chunk in response.iter_bytes():
                        content.extend(chunk)
                        require(len(content) <= 2_000_000, "QUESTION_SOURCE_TOO_LARGE", "公开目录超过大小限制", 422)
                    html = content.decode("utf-8", errors="replace")
                    require(not re.search(r"/account/sign_in|/login(?:/|$)", urlsplit(url).path)
                            and not re.search(r"<title>\s*(?:登录|安全验证|访问验证|验证码)", html),
                            "QUESTION_SOURCE_UNAVAILABLE", "目录需要登录或访问验证，本轮跳过", 503)
                    return html
        require(False, "QUESTION_SOURCE_UNAVAILABLE", "公开目录重定向次数过多", 503)

    def parse(self, html, url):
        parser = DirectoryLinks()
        parser.feed(html)
        result = {}
        for href, title in parser.links:
            try:
                parsed = urlsplit(urljoin(url, href))
                port = parsed.port
            except ValueError:
                continue
            if (parsed.scheme != "https" or parsed.hostname not in HOSTS[self.platform]
                    or port not in (None, 443) or parsed.username or parsed.password
                    or not re.fullmatch(ARTICLE_PATHS[self.platform], parsed.path)):
                continue
            if not title or not re.search(self.options.get("index_title_pattern", r"面经|面试|八股|interview"), title, re.I):
                continue
            # Recruitment, advertisements and interview tool promotions are not interview experiences.
            if re.search(r"招聘|内推|招人|急招|广告|课程|训练营", title):
                continue
            canonical = urlunsplit(("https", parsed.hostname.removeprefix("www.") if self.platform == "TESTERHOME"
                                    else parsed.hostname, parsed.path.rstrip("/"), "", ""))
            labels = [label for rule in self.options.get("company_path_rules", [])
                      if re.search(rule["pattern"], title + " " + parsed.path) for label in rule["companies"]]
            result[canonical] = {"path": urlsplit(canonical).path, "url": canonical,
                                 "title": title[:500], "company_labels": list(dict.fromkeys(labels))}
        return list(result.values())

    def records(self):
        cursor = dict(self.source.get("cursor_json") or {})
        entrypoints = self.options.get("index_urls") or [self.source["source_url"]]
        # Rotate bounded pages so a large channel cannot monopolize the worker.
        offset = int(cursor.get("index_cursor", 0)) % len(entrypoints)
        limit = min(3, max(1, int(self.options.get("max_index_pages_per_run", 2))))
        results, errors = {}, []
        for step in range(min(limit, len(entrypoints))):
            url = entrypoints[(offset + step) % len(entrypoints)]
            try:
                for record in self.parse(self.fetch(self.validate_url(url)), url):
                    results[record["url"]] = record
            except Exception as exc:
                errors.append(str(exc)[:220])
        cursor.update(index_cursor=offset + min(limit, len(entrypoints)), fetch_errors=errors)
        return list(results.values())[:200], cursor
