"""VIP grants use the same user lock as monetary/interview entitlements."""

from datetime import timedelta

from sqlalchemy import select

from app.core.errors import require
from app.core.security import new_id, utcnow
from app.db import question_practice_repository as repo
from app.modules.media.service import aware
from app.modules.shared import Service


class MembershipService(Service):
    def view(self):
        table = repo.table("membership_grants")
        grants = self.db.execute(
            select(table)
            .where(table.c.user_id == self.uid, table.c.status == "ACTIVE")
            .order_by(table.c.created_at, table.c.id)
        ).mappings()
        expiry = None
        for grant in grants:
            issued = aware(grant["created_at"])
            expiry = max(issued, expiry or issued) + timedelta(days=grant["days"])
        active = bool(expiry and expiry > utcnow())
        return {
            "level": "VIP" if active else "FREE",
            "active": active,
            "expires_at": expiry.isoformat() if expiry else None,
        }

    def grant(self, days, source_key, order_id=None):
        require(1 <= days <= 36500, "MEMBERSHIP_INVALID_DAYS", "VIP天数超出范围", 422)
        repo.lock_owner(self.db, self.uid)
        table = repo.table("membership_grants")
        existing = self.db.execute(select(table.c.id).where(table.c.source_key == source_key)).first()
        if not existing:
            self.db.execute(
                table.insert().values(
                    id=new_id(),
                    user_id=self.uid,
                    level="VIP",
                    days=days,
                    source_key=source_key,
                    order_id=order_id,
                    status="ACTIVE",
                )
            )
        return self.view()

    def revoke_order(self, order_id):
        repo.lock_owner(self.db, self.uid)
        table = repo.table("membership_grants")
        self.db.execute(
            table.update()
            .where(table.c.user_id == self.uid, table.c.order_id == order_id)
            .values(status="REVOKED", updated_at=utcnow())
        )
