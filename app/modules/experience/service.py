from sqlalchemy import delete

from app.core.errors import require
from app.core.security import new_id, utcnow
from app.db import experience_feedback_repository as repo
from app.db import question_practice_repository as practice_repo
from app.db.experience_feedback_schema_v1 import DIMENSIONS
from app.db.models import Interview
from app.db.repository import owned
from app.modules.shared import Service


class ExperienceService(Service):
    def authorize(self, interview_id, practice_session_id, submitting=False):
        require(bool(interview_id) != bool(practice_session_id), "EXPERIENCE_RESOURCE_REQUIRED", "请选择一次面试或真题练习", 422)
        if interview_id:
            row = owned(self.db, Interview, interview_id, self.uid)
            require(not row.deleted_at, "RESOURCE_NOT_FOUND", "面试不存在", 404)
            status = row.status
            field, resource = "interview_id", row.id
        else:
            row = practice_repo.owned_session(self.db, practice_session_id, self.uid)
            status = row["status"]
            field, resource = "practice_session_id", row["id"]
        if submitting:
            require(status in ("FINISHING", "COMPLETED", "REPORT_FAILED"), "EXPERIENCE_NOT_FINISHED", "本次作答结束后才可评价", 409)
        return field, resource

    def view(self, row):
        if not row:
            return None
        return {"id": row["id"], "user_id": str(row["user_id"]), "interview_id": row["interview_id"],
                "practice_session_id": row["practice_session_id"], "ratings": {code: row[code] for code in DIMENSIONS},
                "comment": self.rt.security.decrypt(row["comment_encrypted"]) if row["comment_encrypted"] else "",
                "created_at": row["created_at"], "updated_at": row["updated_at"]}

    def get(self, interview_id=None, practice_session_id=None):
        field, resource = self.authorize(interview_id, practice_session_id)
        return {"feedback": self.view(repo.find(self.db, self.uid, field, resource)), "dimensions": DIMENSIONS}

    def listing(self, page, size):
        rows, total = repo.listing(self.db, page, size, uid=self.uid)
        return {"items": [self.view(row) for row in rows], "total": total, "page": page, "page_size": size}

    def submit(self, data, key):
        practice_repo.lock_owner(self.db, self.uid)
        def save():
            field, resource = self.authorize(data.interview_id, data.practice_session_id, submitting=True)
            row = repo.find(self.db, self.uid, field, resource)
            values = {**data.ratings.model_dump(), "comment_encrypted": self.rt.security.encrypt(data.comment.strip()) if data.comment.strip() else None,
                      "updated_at": utcnow()}
            table = repo.table()
            if row:
                self.db.execute(table.update().where(table.c.id == row["id"]).values(**values))
            else:
                self.db.execute(table.insert().values(id=new_id(), user_id=self.uid, **{field: resource}, **values))
            self.audit("EXPERIENCE_FEEDBACK_SAVED", resource)
            return self.get(data.interview_id, data.practice_session_id)
        return self.idem("experience:submit", key, data.model_dump(), save)

    def erase(self):
        table = repo.table()
        self.db.execute(delete(table).where(table.c.user_id == self.uid))
