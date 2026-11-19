"""Durable practice report jobs, added after the published practice/VIP schema."""

import sqlalchemy as sa

STATUS_COMMENT = "会话状态：IN_PROGRESS=作答中，FINISHING=后台生成复盘，REPORT_FAILED=复盘失败可重试，COMPLETED=已评分，CANCELLED=已清除；统一状态机迁移"


def report_task_column(with_fk=True):
    constraints = [sa.ForeignKey("outbox_events.id", name="fk_practice_report_task")] if with_fk else []
    return sa.Column("report_task_id", sa.String(36), *constraints, nullable=True,
                     comment="当前单题复盘生成任务ID，关联outbox_events.id；重试沿用任务，重新生成创建新任务")


def extend(metadata):
    sessions = metadata.tables["question_practice_sessions"]
    sessions.append_column(report_task_column())
    sessions.c.status.comment = STATUS_COMMENT
