from sqlalchemy import select

from app.core.errors import require
from app.db.models import MediaAsset


def lock_media(session, asset_id, user_id):
    row = session.scalar(
        select(MediaAsset)
        .where(MediaAsset.id == asset_id, MediaAsset.user_id == user_id)
        .with_for_update()
        .execution_options(populate_existing=True)
    )
    require(row is not None, "RESOURCE_NOT_FOUND", "文件不存在", 404)
    return row
