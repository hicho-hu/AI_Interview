from sqlalchemy.orm import registry

from app.db.models import Base
from app.db.sms_schema_v1 import define

mapper_registry = registry()
for name, table in zip(("SMSChannel", "SMSTemplateConfig", "SMSChallenge"), define(Base.metadata)):
    cls = type(name, (), {})
    mapper_registry.map_imperatively(cls, table)
    globals()[name] = cls
