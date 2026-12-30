from sqlalchemy import select

from app.core.errors import require
from app.db.models import MediaAsset, Task


def media_page(session, user_id, *, interview_id=None, turn_id=None, media_type=None, page=1, page_size=20):
    from app.db.repository import page_query

    stmt = select(MediaAsset).where(MediaAsset.user_id == user_id, MediaAsset.status != "DELETED")
    if interview_id:
        stmt = stmt.where(MediaAsset.interview_id == interview_id)
    if turn_id:
        stmt = stmt.where(MediaAsset.turn_id == turn_id)
    if media_type:
        stmt = stmt.where(MediaAsset.media_type == media_type)
    return page_query(session, stmt.order_by(MediaAsset.created_at, MediaAsset.id), page, page_size)


def processing_video_task(session, asset_id):
    return session.scalar(select(Task).where(Task.event_type == "PROCESS_VIDEO", Task.aggregate_id == asset_id)
                          .order_by(Task.created_at).limit(1))


def lock_media(session, asset_id, user_id):
    row = session.scalar(
        select(MediaAsset)
        .where(MediaAsset.id == asset_id, MediaAsset.user_id == user_id)
        .with_for_update()
        .execution_options(populate_existing=True)
    )
    require(row is not None, "RESOURCE_NOT_FOUND", "文件不存在", 404)
    return row
