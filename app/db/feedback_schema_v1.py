"""Frozen feedback-center schema additions for p5e9a718bd04."""

import sqlalchemy as sa

CATEGORY_COMMENT = "反馈类目：FUNCTION=功能异常，ACCOUNT=账号登录，CONTENT=面试题目，REPORT=复盘报告，BILLING=权益支付，PRIVACY=隐私问题，SUGGESTION=体验建议，OTHER=其他"
STATUS_COMMENT = "处理状态：OPEN=待处理，RESOLVED=处理完成，REJECTED=无需处理；历史IN_REVIEW归入待处理"
USER_COMMENT = "反馈提交用户，BIGINT关联users.id；已登录记录真实UID，匿名反馈为空，不创建虚拟账号"
KEY_INDEX = "uq_feedback_submission_key"


def columns():
    return [
        sa.Column("page_path", sa.String(300), nullable=True,
                  comment="用户提交反馈所在页面的相对路径；不含查询参数或片段，历史反馈为空，不能作为可信业务身份"),
        sa.Column("submission_key_hash", sa.String(64), nullable=True,
                  comment="提交幂等键与真实用户或匿名范围绑定的HMAC；唯一索引uq_feedback_submission_key，旧接口无键时为空"),
        sa.Column("submission_hash", sa.String(64), nullable=True,
                  comment="反馈提交参数及真实用户身份的HMAC，用于拒绝同幂等键换参；不保存反馈明文"),
        sa.Column("ip_hash", sa.String(64), nullable=True,
                  comment="提交来源IP的HMAC，用于匿名反馈持久化频控，不保存明文IP；历史记录为空"),
    ]
