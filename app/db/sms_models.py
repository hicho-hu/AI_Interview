from sqlalchemy.orm import registry

from app.db.models import Base
from app.db.sms_schema_v1 import define
from app.db.wechat_schema_v1 import sms_context_column

mapper_registry = registry()
tables = define(Base.metadata)
tables[2].append_column(sms_context_column())
for name, table in zip(("SMSChannel", "SMSTemplateConfig", "SMSChallenge"), tables):
    cls = type(name, (), {})
    mapper_registry.map_imperatively(cls, table)
    globals()[name] = cls
