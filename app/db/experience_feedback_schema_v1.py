"""Five-dimensional candidate experience ratings, independent of AI scores."""

import sqlalchemy as sa

from app.core.security import new_id, utcnow
from app.db.types import MYSQL_TABLE_OPTIONS, LongText, UserId, UTCDateTime

DIMENSIONS = {
    "question_quality": "题目质量",
    "followup_experience": "追问体验",
    "pacing": "节奏安排",
    "interaction": "交互流畅度",
    "overall": "整体满意度",
}


def define(metadata):
    return sa.Table("experience_feedback", metadata,
        sa.Column("id", sa.String(36), primary_key=True, default=new_id, comment="面试体验评价ID（UUID）"),
        sa.Column("user_id", UserId(), sa.ForeignKey("users.id"), nullable=False, index=True, comment="评价所属用户数字ID，关联users.id；仅面试本人可提交及修改"),
        sa.Column("interview_id", sa.String(36), sa.ForeignKey("interviews.id"), nullable=True, unique=True, comment="模拟面试ID，关联interviews.id；与practice_session_id二选一，每场仅一份评价"),
        sa.Column("practice_session_id", sa.String(36), sa.ForeignKey("question_practice_sessions.id"), nullable=True, unique=True, comment="单题实操作答会话ID，关联question_practice_sessions.id；再次作答按新会话独立评价"),
        *(sa.Column(code, sa.Integer, nullable=False, comment=f"{label}星级：1星最低、5星最高；用户主观体验评价，不参与AI能力评分") for code,label in DIMENSIONS.items()),
        sa.Column("comment_encrypted", LongText, nullable=True, comment="加密的用户补充建议；选填，最多1000字符；仅本人及有反馈权限的管理员可读"),
        sa.Column("created_at", UTCDateTime(), nullable=False, default=utcnow, comment="首次提交评价时间（UTC）"),
        sa.Column("updated_at", UTCDateTime(), nullable=False, default=utcnow, onupdate=utcnow, comment="最后修改评价时间（UTC）"),
        sa.CheckConstraint("(interview_id IS NOT NULL AND practice_session_id IS NULL) OR (interview_id IS NULL AND practice_session_id IS NOT NULL)", name="ck_experience_one_resource"),
        *(sa.CheckConstraint(f"{code} BETWEEN 1 AND 5", name=f"ck_experience_{code}_stars") for code in DIMENSIONS),
        comment="用户提交的五维1至5星面试体验评价，覆盖模拟面试及单题实操；与AI复盘评分分离，支持幂等修改", **MYSQL_TABLE_OPTIONS)
