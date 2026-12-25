"""Immutable realtime telemetry schema; stores no audio, transcript, or model prompts."""

import sqlalchemy as sa

from app.core.security import new_id, utcnow
from app.db.types import MYSQL_TABLE_OPTIONS, UserId, UTCDateTime

TURN_TYPE_COMMENT = "题目类型：QUESTION=主问题，FOLLOW_UP=追问，CLARIFICATION=澄清，SUPPLEMENT=用户主动补充上一轮回答，按原问题合并上下文且保留独立回答证据"


def define(metadata, references=False):
    if references:
        for name, kind in (("users", UserId()), ("interviews", sa.String(36)), ("interview_turns", sa.String(36))):
            if name not in metadata.tables:
                sa.Table(name, metadata, sa.Column("id", kind, primary_key=True))

    def col(name, kind, comment, *args, **kwargs):
        return sa.Column(name, kind, *args, comment=comment, nullable=kwargs.pop("nullable", False), **kwargs)

    return sa.Table(
        "interview_realtime_metrics", metadata,
        col("id", sa.String(36), "实时质量采样记录ID，UUID", primary_key=True, default=new_id),
        col("created_at", UTCDateTime(), "服务端接收采样时间，UTC", default=utcnow),
        col("user_id", UserId(), "面试所属用户数字UID，关联users.id", sa.ForeignKey("users.id")),
        col("interview_id", sa.String(36), "模拟面试流程ID，关联interviews.id", sa.ForeignKey("interviews.id")),
        col("turn_id", sa.String(36), "关联正式问答轮次interview_turns.id；连接级事件可为空", sa.ForeignKey("interview_turns.id"), nullable=True),
        col("sample_id", sa.String(96), "客户端稳定采样编号；同一用户重复上报此编号只记录一次"),
        col("response_id", sa.String(96), "本次AI响应编号，用于区分已取消或迟到的音频与文本；可为空", nullable=True),
        col("client", sa.String(16), "采样来源：WEB=网页，WECHAT=微信小程序，SERVER=服务端"),
        col("event", sa.String(32), "事件：TURN_SWITCH=回答结束到播放开始，MODEL_WAIT=模型等待，PLAYBACK_STALL=播放卡顿，RECONNECT=连接恢复，VIDEO_DEGRADED=录像降级，BOUNDARY_FEEDBACK=用户标注判停结果"),
        col("duration_ms", sa.Integer, "该事件客户端测得的耗时，单位毫秒；无耗时信息时为空", nullable=True),
        col("outcome", sa.String(16), "事件结果：OK=成功，TIMEOUT=超时，ERROR=异常，CANCELLED=取消，INCORRECT=用户标注误判"),
        sa.UniqueConstraint("user_id", "sample_id", name="uq_realtime_metric_owner_sample"),
        sa.Index("ix_realtime_metric_window", "created_at", "client", "event"),
        sa.Index("ix_realtime_metric_interview", "interview_id", "turn_id"),
        comment="实时面试延迟与异常采样；客户端自报与真实样本标注分开统计，不保存原始音视频、回答文本或密钥",
        **MYSQL_TABLE_OPTIONS,
    )
