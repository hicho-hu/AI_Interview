"""Published catalog lookup; an intentionally retired catalog stays unavailable."""

from sqlalchemy import or_, select

from app.db.admin_models import AdminUser, Product
from app.db.models import Order


def published(db, code=None):
    query = select(Product).where(Product.status == "PUBLISHED")
    if code is not None:
        query = query.where(Product.code == code)
    return db.scalars(query.order_by(Product.code, Product.version.desc())).all()


def configured(db):
    return db.scalar(select(Product.id).limit(1)) is not None


def current(db, code):
    rows = published(db, code)
    return rows[0] if rows else None


def latest(db, code):
    return db.scalar(select(Product).where(Product.code == code).order_by(Product.version.desc()).limit(1))


def operator(db, admin_id=None):
    query = select(AdminUser).where(AdminUser.role == "SUPER_ADMIN", AdminUser.status == "ACTIVE")
    if admin_id is not None:
        query = query.where(AdminUser.id == admin_id)
    return db.scalar(query.order_by(AdminUser.created_at, AdminUser.id).limit(1).with_for_update())


def locked_catalog(db):
    return db.scalars(select(Product).order_by(Product.code, Product.version).with_for_update()).all()


def has_paid(db, user_id):
    return (
        db.scalar(
            select(Order.id)
            .where(
                Order.user_id == user_id,
                or_(Order.paid_at.is_not(None), Order.status.in_(("PAID", "REFUNDED"))),
            )
            .limit(1)
        )
        is not None
    )


def pending(db, user_id, code):
    return db.scalar(
        select(Order)
        .where(Order.user_id == user_id, Order.product_code == code, Order.status == "PENDING")
        .order_by(Order.created_at, Order.id)
        .limit(1)
    )
