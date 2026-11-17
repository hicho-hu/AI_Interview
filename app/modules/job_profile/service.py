from sqlalchemy import select

from app.core.errors import require
from app.db.models import Interview, JobProfile, MediaAsset, ResumeAsset, Task
from app.db.repository import owned
from app.db.resume_repository import library_rows, lock_resume_library, resume_page
from app.modules.identity.service import IdentityService
from app.modules.job_profile.resume_facts import resume_facts
from app.modules.shared import Service
from app.providers.storage import extract_resume
from app.schemas.contracts import JobStructure

RESUME_ERRORS = {
    "RESUME_TEXT_UNAVAILABLE": "未提取到可读文字，请上传可复制文字的 PDF 或 DOCX，扫描件请先进行文字识别。",
    "RESUME_TEXT_TOO_LONG": "简历文字超过 60000 字，请精简后上传。",
    "RESUME_UNSAFE": "文档包含加密、脚本、宏或不安全的外部资源，请重新导出为普通 PDF 或 DOCX。",
    "RESUME_INVALID_DOCUMENT": "文件无法读取，请重新导出为 PDF 或 DOCX 后上传。",
    "MEDIA_NOT_UPLOADED": "简历原文件暂时不可用，请重新上传。",
    "AI_OUTPUT_INVALID": "旧版解析结果校验失败，请点击重新解析，系统将使用新的文字提取方式。",
}


class JobService(Service):
    def update(self, job_id, data):
        row = owned(self.db, JobProfile, job_id, self.uid)
        require(
            not self.db.scalar(select(Interview.id).where(Interview.job_profile_id == job_id)),
            "JOB_IN_USE",
            "已有面试使用此岗位，请创建新版本",
            409,
        )
        row.job_title, row.seniority = data.job_title, data.seniority
        row.jd_encrypted = self.rt.security.encrypt(data.jd_text)
        row.profile_encrypted, row.status = None, "PREPARING"
        row.task_id = self.task("PARSE_JOB", row.id).id
        return self.view(row)

    def create(self, data):
        IdentityService(self.rt, self.db, self.uid).require_consents("PRIVACY", "TERMS", "AI_PROCESSING")
        row = JobProfile(
            user_id=self.uid,
            job_title=data.job_title,
            seniority=data.seniority,
            jd_encrypted=self.rt.security.encrypt(data.jd_text),
        )
        self.db.add(row)
        self.db.flush()
        row.task_id = self.task("PARSE_JOB", row.id).id
        self.audit("JOB_CREATED", row.id)
        return self.view(row)

    def parse(self, row):
        IdentityService(self.rt, self.db, self.uid).require_consents("PRIVACY", "TERMS", "AI_PROCESSING")
        profile = self.rt.ai(
            self.db,
            self.uid,
            "job",
            {
                "job_title": row.job_title,
                "jd_text": self.rt.security.decrypt(row.jd_encrypted),
                "seniority": row.seniority,
            },
            JobStructure,
            request_id=self.rid,
        )
        row.profile_encrypted = self.encrypt_json(profile)
        row.status = "READY"
        return {"job_profile_id": row.id, "status": row.status}

    def view(self, row):
        return {
            "id": row.id,
            "job_title": row.job_title,
            "seniority": row.seniority,
            "jd_text": self.rt.security.decrypt(row.jd_encrypted),
            "status": row.status,
            "structure": self.decrypt_json(row.profile_encrypted),
            "task_id": row.task_id,
            "created_at": str(row.created_at),
        }

    def delete(self, job_id):
        row = owned(self.db, JobProfile, job_id, self.uid)
        used = self.db.scalar(select(Interview.id).where(Interview.job_profile_id == job_id))
        active = self.db.scalar(
            select(Interview.id).where(Interview.job_profile_id == job_id, Interview.deleted_at.is_(None))
        )
        require(not active, "JOB_IN_USE", "岗位已有面试记录，请先删除相关面试", 409)
        if used:
            row.job_title, row.jd_encrypted = "[已删除]", self.rt.security.encrypt("[已删除]")
            row.profile_encrypted, row.status = None, "DELETED"
        else:
            self.db.delete(row)
        self.audit("JOB_DELETED", job_id)
        return {"deleted": True}


class ResumeService(Service):
    def parse(self, row, content=None):
        IdentityService(self.rt, self.db, self.uid).require_consents("PRIVACY", "TERMS")
        asset = owned(self.db, MediaAsset, row.asset_id, self.uid)
        text = extract_resume(
            content if content is not None else self.rt.storage.read(asset.object_key), asset.mime_type
        )
        structure = resume_facts(text)
        row.text_encrypted = self.rt.security.encrypt(text)
        row.summary_encrypted = self.encrypt_json(structure)
        row.parse_status = "READY"
        return {"resume_id": row.id, "status": "READY"}

    def view(self, row, asset=None):
        from app.modules.media.service import MediaService

        require(row.parse_status != "DELETED", "RESOURCE_NOT_FOUND", "简历不存在", 404)
        asset = asset or owned(self.db, MediaAsset, row.asset_id, self.uid)
        media = MediaService(self.rt, self.db, self.uid).view(asset)
        task = self.db.get(Task, row.task_id) if row.task_id and row.parse_status == "FAILED" else None
        error = task.error_code if task and row.parse_status == "FAILED" else None
        return {
            "id": row.id,
            "asset_id": row.asset_id,
            "parse_status": row.parse_status,
            "summary": self.decrypt_json(row.summary_encrypted),
            "task_id": row.task_id,
            "created_at": str(row.created_at),
            "filename": asset.filename,
            "size_bytes": asset.size_bytes,
            "content_type": asset.mime_type,
            "available": media["status"] == "READY",
            "download_url": media["download_url"],
            "expires_at": media["expires_at"],
            "error_code": error,
            "error_message": RESUME_ERRORS.get(error, "解析未完成，请重新解析或重新导出文件后上传。")
            if row.parse_status == "FAILED"
            else None,
        }

    def list(self, page, page_size):
        rows, total = resume_page(self.db, self.uid, page, page_size)
        return {
            "items": [self.view(row, asset) for row, asset in rows],
            "total": total,
            "page": page,
            "page_size": page_size,
        }

    def delete(self, resume_id):
        from app.modules.media.service import MediaService

        lock_resume_library(self.db, self.uid)
        row = owned(self.db, ResumeAsset, resume_id, self.uid)
        asset = owned(self.db, MediaAsset, row.asset_id, self.uid)
        # Remove older duplicates as well so deleting a name cannot reveal a stale copy.
        identifiers = library_rows(self.db, self.uid, asset.filename, unique=False)
        for identifier in identifiers:
            duplicate = owned(self.db, ResumeAsset, identifier, self.uid)
            duplicate.parse_status, duplicate.text_encrypted, duplicate.summary_encrypted = (
                "DELETED",
                None,
                None,
            )
            MediaService(self.rt, self.db, self.uid, self.rid).delete(duplicate.asset_id)
        self.audit("RESUME_DELETED", row.id)
        return {"deleted": True}
