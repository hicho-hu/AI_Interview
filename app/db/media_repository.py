from sqlalchemy import select

from app.core.errors import require
from app.db.models import MediaAsset, Task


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
