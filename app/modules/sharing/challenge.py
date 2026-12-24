from app.core.errors import require
from app.core.security import new_id
from app.db import share_challenge_repository as challenges
from app.db import share_repository as repo
from app.modules.billing.service import BillingService
from app.modules.identity.service import IdentityService
from app.modules.question_practice.service import QuestionPracticeService


class ShareChallengeService(QuestionPracticeService):
    repo = challenges
    report_event = "GENERATE_SHARE_REPORT"

    def view(self, row):
        return {**super().view(row), "voice_enabled": False}

    def start_share(self, token, key):
        BillingService(self.rt, self.db, self.uid).lock_user()

        def once():
            row = repo.get_link(self.db, token)
            snapshot = self.decrypt_json(row["snapshot_encrypted"])
            require(row["scene"] in ("CHALLENGE", "HELP"), "SHARE_INVALID_SCENE", "请从题目挑战入口作答", 409)
            IdentityService(self.rt, self.db, self.uid).require_consents("PRIVACY", "TERMS", "AI_PROCESSING")
            rules = self.entitlements().rules()
            require(rules["enabled"], "PRACTICE_DISABLED", "题目实操暂未开放", 409)
            previous = repo.challenged(self.db, self.uid, row["question_hash"])
            if previous and previous["status"] == "IN_PROGRESS":
                return self.view(previous)
            quota = self.entitlements().view()
            require(
                previous or quota["unlimited"] or quota["remaining_unlocks"] > 0,
                "QUESTION_UNLOCK_REQUIRED",
                "体验次数已用完，请开通VIP或完成模拟面试获得奖励",
                403,
            )
            sid = new_id()
            content = {
                "question": {"question_text": snapshot["question"]},
                "company": None,
                "position_code": None,
                "rounds": [{"round_no": 1, "question": snapshot["question"], "answer": None}],
            }
            repo.insert(
                self.db,
                "share_challenges",
                id=sid,
                user_id=self.uid,
                share_id=row["id"],
                question_hash=row["question_hash"],
                max_rounds=rules["max_rounds"],
                content_encrypted=self.encrypt_json(content),
                status="IN_PROGRESS",
            )
            return self.view(challenges.owned_session(self.db, sid, self.uid))

        return self.idem("share:challenge:" + token, key, {}, once)

    def answer(self, sid, data, key):
        require(
            data.mode == "TEXT" and not data.asset_id, "MEDIA_INVALID_SCOPE", "挑战页面请提交文字回答", 422
        )
        return super().answer(sid, data, key)
