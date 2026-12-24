"""Configurable lifetime question unlocks and once-per-interview rewards."""

from sqlalchemy import select

from app.core.errors import require
from app.core.security import new_id, utcnow
from app.db import question_practice_repository as repo
from app.db.models import Interview, Turn
from app.db.question_practice_schema_v1 import default_rules
from app.modules.membership.service import MembershipService
from app.modules.shared import Service
from app.schemas.question_practice import PracticeRules


class PracticeEntitlements(Service):
    def rules(self):
        table = repo.table("question_practice_rules")
        row = (
            self.db.execute(select(table).where(table.c.id == "default")).mappings().first()
            or default_rules()
        )
        return {key: row[key] for key in ("version", *PracticeRules.model_fields)}

    def configure(self, data):
        table = repo.table("question_practice_rules")
        self.db.execute(select(table).where(table.c.id == "default").with_for_update()).first()
        values = {
            **data.model_dump(exclude={"reason"}),
            "version": self.rules()["version"] + 1,
            "updated_at": utcnow(),
        }
        result = self.db.execute(table.update().where(table.c.id == "default").values(**values))
        if not result.rowcount:
            self.db.execute(table.insert().values(**(default_rules() | values)))
        return self.rules()

    def view(self):
        rules = self.rules()
        membership = MembershipService(self.rt, self.db, self.uid).view()
        unlocked = repo.unlocked_ids(self.db, self.uid)
        from app.db.share_repository import challenge_count

        used = len(unlocked) + challenge_count(self.db, self.uid)
        reward = repo.reward_total(self.db, self.uid)
        return {
            "membership": membership,
            "rules": rules,
            "unlimited": membership["active"] and rules["vip_all_questions"],
            "base_limit": rules["free_question_limit"],
            "reward_unlocks": reward,
            "unlocked_count": used,
            "remaining_unlocks": max(0, rules["free_question_limit"] + reward - used),
        }

    def unlock(self, qid):
        repo.lock_owner(self.db, self.uid)
        quota = self.view()
        require(quota["rules"]["enabled"], "PRACTICE_DISABLED", "真题实操暂未开放", 409)
        if qid in repo.unlocked_ids(self.db, self.uid) or quota["unlimited"]:
            return
        require(
            quota["remaining_unlocks"] > 0,
            "QUESTION_UNLOCK_REQUIRED",
            "解锁次数已用完，请开通VIP或完成模拟面试获得奖励",
            403,
        )
        self.db.execute(
            repo.table("question_unlocks").insert().values(id=new_id(), user_id=self.uid, question_id=qid)
        )

    def reward_interview(self, interview):
        if interview.status != "COMPLETED" or interview.deleted_at:
            return
        # Failed, cancelled and empty interviews never generate unlock rewards.
        answered = self.db.scalar(
            select(Turn.id).where(Turn.interview_id == interview.id, Turn.status == "COMPLETED").limit(1)
        )
        rules = self.rules()
        if not answered or not rules["enabled"] or not rules["interview_reward"]:
            return
        repo.lock_owner(self.db, self.uid)
        table = repo.table("question_unlock_rewards")
        if not self.db.execute(select(table.c.id).where(table.c.interview_id == interview.id)).first():
            owner = self.db.get(Interview, interview.id)
            require(owner.user_id == self.uid, "RESOURCE_NOT_FOUND", "面试不存在", 404)
            self.db.execute(
                table.insert().values(
                    id=new_id(),
                    user_id=self.uid,
                    interview_id=interview.id,
                    quantity=rules["interview_reward"],
                    rule_version=rules["version"],
                )
            )
