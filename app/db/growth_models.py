"""Account and growth ORM mappings, separate from historical schema snapshots."""

from sqlalchemy import Index
from sqlalchemy.orm import registry

from app.db.growth_schema_v2 import define_tables
from app.db.models import Base
from app.db.sms_schema_v1 import phone_columns

mapper_registry = registry()
names = (
    "UserAccount",
    "EmailChallenge",
    "InvitationCode",
    "InvitationConfig",
    "ReferralRegistration",
    "InvitationReward",
    "PromotionLink",
    "PromotionAttribution",
    "PromotionCommission",
)
tables = define_tables(Base.metadata)
for column in phone_columns():
    Base.metadata.tables["user_accounts"].append_column(column)
Index("uq_account_login_phone", Base.metadata.tables["user_accounts"].c.login_phone_hash, unique=True)
for name, table in zip(names, tables):
    cls = type(name, (), {})
    mapper_registry.map_imperatively(cls, table)
    globals()[name] = cls
