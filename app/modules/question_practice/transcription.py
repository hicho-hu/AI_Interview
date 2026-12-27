"""Practice authorization for the shared streaming ASR transport; no automatic submission."""

from sqlalchemy import func, select

from app.core.errors import require
from app.core.security import utcnow
from app.db import question_practice_repository as repo
from app.db.models import AICallLog
from app.modules.identity.service import IdentityService
from app.modules.question_practice.entitlements import PracticeEntitlements
from app.modules.shared import Service


class PracticeCaptionScope:
    def __init__(self, rt, sid):
        self.rt, self.sid = rt, sid

    def authorize(self, token, requested_round):
        rt = self.rt
        with rt.db.session() as db:
            user, _ = IdentityService(rt, db).authenticate(token)
            require(user.status == "ACTIVE", "AUTH_UNAUTHORIZED", "账号不可用", 401)
            IdentityService(rt, db, user.id).require_consents("PRIVACY", "TERMS", "AI_PROCESSING", "MICROPHONE")
            row = repo.owned_session(db, self.sid, user.id)
            require(PracticeEntitlements(rt, db, user.id).rules()["voice_enabled"],
                    "PRACTICE_VOICE_DISABLED", "语音输入暂未开放", 403)
            content = Service(rt, db, user.id).decrypt_json(row["content_encrypted"], {})
            current = next((turn for turn in content.get("rounds", []) if turn.get("answer") is None), None)
            require(row["status"] == "IN_PROGRESS" and current and str(current["round_no"]) == requested_round,
                    "PRACTICE_INVALID_STATE", "当前问题不可录音", 409)
            used = db.scalar(select(func.coalesce(func.sum(AICallLog.cost_microunits), 0)).where(
                AICallLog.user_id == user.id, AICallLog.units["practice_session_id"].as_string() == self.sid))
            daily = db.scalar(select(func.coalesce(func.sum(AICallLog.cost_microunits), 0)).where(
                AICallLog.created_at >= utcnow().replace(hour=0, minute=0, second=0, microsecond=0)))
            require(used < rt.settings.provider_cost_limit_microunits
                    and daily < rt.settings.global_daily_cost_limit_microunits,
                    "AI_COST_LIMIT", "AI 成本预算已用完", 403)
            return user.id, requested_round, "zh-CN", used, daily
