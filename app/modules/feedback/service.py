"""Feedback intake and operator processing using existing durable feedback records."""

from datetime import timedelta

from sqlalchemy.exc import IntegrityError

from app.core.errors import require
from app.core.security import utcnow
from app.db import feedback_repository as repository
from app.db.admin_repository import mask
from app.db.models import Interview
from app.db.repository import owned
from app.modules.shared import Service, dump

CATEGORIES = {
    "FUNCTION": "功能异常", "ACCOUNT": "账号与登录", "CONTENT": "面试与题目", "REPORT": "复盘报告",
    "BILLING": "权益与支付", "PRIVACY": "隐私问题", "SUGGESTION": "体验建议", "OTHER": "其他",
}
STATUSES = {"OPEN": "待处理", "IN_REVIEW": "待处理", "RESOLVED": "处理完成", "REJECTED": "无需处理"}


class FeedbackService(Service):
    def view(self, row, preview=False):
        result = {key: getattr(row, key) for key in ("id", "interview_id", "category", "status", "page_path", "created_at", "updated_at")}
        result.update(category_label=CATEGORIES.get(row.category, row.category), status_label=STATUSES.get(row.status, row.status))
        content = self.rt.security.decrypt(row.content_encrypted)
        if preview:
            result.update(content_preview=content[:120], has_reply=bool(row.reply_encrypted))
        else:
            result.update(content=content, reply=self.rt.security.decrypt(row.reply_encrypted) if row.reply_encrypted else None)
        return result

    def submit(self, data, key=None, ip="unknown"):
        if self.uid:
            user = repository.lock_owner(self.db, self.uid)
            require(user and user.status == "ACTIVE", "AUTH_UNAUTHORIZED", "请先登录", 401)
        if key is not None:
            require(1 <= len(key) <= 120, "IDEMPOTENCY_REQUIRED", "请提供1至120字符的幂等键")
        digest = self.rt.security.identity_hash("feedback-key:" + (self.uid or "anonymous") + ":" + key) if key else None
        fingerprint = self.rt.security.identity_hash(dump({"owner": self.uid, **data.model_dump()}))
        ip_hash = self.rt.security.identity_hash("feedback-ip:" + ip)

        def previous_result(current=False):
            previous = repository.submission(self.db, digest, current) if digest else None
            if previous:
                require(previous.submission_hash == fingerprint, "IDEMPOTENCY_CONFLICT", "幂等键已用于不同反馈", 409)
                return {"id": previous.id, "status": previous.status}
            return None

        previous = previous_result()
        if previous:
            return previous
        if data.interview_id:
            require(self.uid, "AUTH_UNAUTHORIZED", "关联面试记录需要登录", 401)
            owned(self.db, Interview, data.interview_id, self.uid)
        for seconds, limit in ((60, 5), (86400, 50)):
            require(repository.recent_count(self.db, utcnow() - timedelta(seconds=seconds), self.uid, ip_hash) < limit,
                    "FEEDBACK_RATE_LIMITED", "反馈提交过于频繁，请稍后再试", 429)
        try:
            with self.db.begin_nested():
                row = repository.create(self.db, user_id=self.uid, interview_id=data.interview_id, category=data.category,
                    content_encrypted=self.rt.security.encrypt(data.content), page_path=data.page_path,
                    submission_key_hash=digest, submission_hash=fingerprint if digest else None, ip_hash=ip_hash)
                if self.uid:
                    self.audit("FEEDBACK_CREATED", row.id)
        except IntegrityError:
            previous = previous_result(current=True)
            if previous:
                return previous
            raise
        return {"id": row.id, "status": row.status}

    def mine(self, page, page_size):
        rows, total = repository.owner_list(self.db, self.uid, page, page_size)
        return {"items": [self.view(row) for row in rows], "total": total, "page": page, "page_size": page_size}


class FeedbackManagement:
    def __init__(self, admin_service):
        self.admin = admin_service
        self.renderer = FeedbackService(admin_service.rt, admin_service.db)

    def listing(self, page, page_size, query, status, category):
        rows, total, owners, summary = repository.admin_list(self.admin.db, page, page_size, query, status, category)
        self.admin.audit("FEEDBACK_LIST_VIEWED", "feedback", "查看问题反馈列表")
        return {"items": [{**self.renderer.view(row, preview=True), "user_id": row.user_id,
                           "user_uid": str(owners[row.user_id].uid) if row.user_id else None,
                           "nickname": mask(owners[row.user_id].nickname) if row.user_id else "匿名用户", "anonymous": row.user_id is None} for row in rows],
                "total": total, "page": page, "page_size": page_size, "summary": summary}

    def detail(self, identity):
        row = repository.detail(self.admin.db, identity)
        require(row, "RESOURCE_NOT_FOUND", "反馈不存在", 404)
        user = repository.owner(self.admin.db, row.user_id)
        self.admin.audit("FEEDBACK_VIEWED", identity, "查阅用户反馈内容")
        return {**self.renderer.view(row), "user_id": row.user_id, "user_uid": str(user.uid) if user else None, "nickname": mask(user.nickname) if user else "匿名用户", "anonymous": row.user_id is None}

    def update(self, identity, data):
        row = repository.detail(self.admin.db, identity, lock=True)
        require(row, "RESOURCE_NOT_FOUND", "反馈不存在", 404)
        previous = row.status
        row.status = data.status
        if data.reply is not None:
            row.reply_encrypted = self.admin.rt.security.encrypt(data.reply) if data.reply else None
        self.admin.db.flush()
        self.admin.audit("FEEDBACK_STATUS_UPDATED", identity, f"反馈状态 {previous} → {data.status}")
        return {"id": row.id, "status": row.status}
