from sqlalchemy.orm import registry

from app.db.models import Base
from app.db.payment_schema_v1 import define

mapper_registry = registry()


class PaymentTransaction:
    pass


mapper_registry.map_imperatively(PaymentTransaction, define(Base.metadata))
