"""Company profile management and explicit question associations."""

from sqlalchemy import select

from app.core.errors import require
from app.db import question_bank_repository as repo


class CompanyService:
    def __init__(self, db):
        self.db = db

    def list(self, public=False):
        return repo.companies(self.db, public)

    def save(self, values, identifier=None):
        if identifier:
            require(repo.get_company(self.db, identifier), "COMPANY_NOT_FOUND", "公司不存在", 404)
        return repo.save_company(self.db, values, identifier)

    def bind(self, question_id, company_ids, evidence_url, association_type):
        items = repo.tables()[3]
        require(
            self.db.execute(select(items.c.id).where(items.c.id == question_id)).first(),
            "QUESTION_NOT_FOUND",
            "题目不存在",
            404,
        )
        rows = [repo.get_company(self.db, value) for value in dict.fromkeys(company_ids)]
        require(all(row is not None for row in rows), "COMPANY_NOT_FOUND", "绑定的公司不存在", 404)
        repo.bind_question(self.db, question_id, rows, evidence_url, association_type, replace=True)
        return {
            "question_id": question_id,
            "company_ids": [row["id"] for row in rows],
            "company_names": [row["name"] for row in rows],
        }

    def bind_positions(self, question_id, position_codes):
        require(
            self.db.execute(
                select(repo.tables()[3].c.id).where(repo.tables()[3].c.id == question_id)
            ).first(),
            "QUESTION_NOT_FOUND",
            "题目不存在",
            404,
        )
        available = {row["code"] for row in repo.positions(self.db, True)}
        require(set(position_codes) <= available, "POSITION_NOT_FOUND", "适用岗位不存在或已停用", 422)
        repo.bind_positions(self.db, question_id, position_codes, replace=True)
        return {"question_id": question_id, "position_codes": position_codes}
