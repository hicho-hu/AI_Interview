"""Payment configuration and transaction queries."""

from sqlalchemy import select

from app.db.admin_models import PaymentConfig
from app.db.models import Order
from app.db.payment_models import PaymentTransaction


def config(db):
    return db.scalar(
        select(PaymentConfig).where(
            PaymentConfig.channel == "WECHAT", PaymentConfig.environment == "production"
        )
    )


def transaction(db, order_id=None, out_trade_no=None, lock=False):
    query = select(PaymentTransaction)
    query = (
        query.where(PaymentTransaction.order_id == order_id)
        if order_id
        else query.where(PaymentTransaction.out_trade_no == out_trade_no)
    )
    return db.scalar(query.with_for_update().execution_options(populate_existing=True) if lock else query)


def pending_for_owner(db, user_id, except_order_id):
    return db.scalars(
        select(PaymentTransaction)
        .join(Order, Order.id == PaymentTransaction.order_id)
        .where(
            Order.user_id == user_id,
            Order.id != except_order_id,
            Order.status == "PENDING",
            PaymentTransaction.status == "PENDING",
        )
    ).all()
