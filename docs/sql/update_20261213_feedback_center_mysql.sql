-- 2026-12-13 问题反馈中心：o4d8f607ac93 -> p5e9a718bd04。
-- 复用feedback表，允许匿名，新增页面路径、幂等及IP散列；更新类目和状态注释，保留历史反馈。
-- 与Alembic upgrade head二选一；不含用户反馈内容或密钥。
SET NAMES utf8mb4;

-- Running upgrade o4d8f607ac93 -> p5e9a718bd04

ALTER TABLE feedback MODIFY user_id BIGINT NULL COMMENT '反馈提交用户，BIGINT关联users.id；已登录记录真实UID，匿名反馈为空，不创建虚拟账号';

ALTER TABLE feedback ADD COLUMN page_path VARCHAR(300) COMMENT '用户提交反馈所在页面的相对路径；不含查询参数或片段，历史反馈为空，不能作为可信业务身份';

ALTER TABLE feedback ADD COLUMN submission_key_hash VARCHAR(64) COMMENT '提交幂等键与真实用户或匿名范围绑定的HMAC；唯一索引uq_feedback_submission_key，旧接口无键时为空';

ALTER TABLE feedback ADD COLUMN submission_hash VARCHAR(64) COMMENT '反馈提交参数及真实用户身份的HMAC，用于拒绝同幂等键换参；不保存反馈明文';

ALTER TABLE feedback ADD COLUMN ip_hash VARCHAR(64) COMMENT '提交来源IP的HMAC，用于匿名反馈持久化频控，不保存明文IP；历史记录为空';

CREATE UNIQUE INDEX uq_feedback_submission_key ON feedback (submission_key_hash);

ALTER TABLE feedback MODIFY category VARCHAR(30) NOT NULL COMMENT '反馈类目：FUNCTION=功能异常，ACCOUNT=账号登录，CONTENT=面试题目，REPORT=复盘报告，BILLING=权益支付，PRIVACY=隐私问题，SUGGESTION=体验建议，OTHER=其他';

ALTER TABLE feedback MODIFY status VARCHAR(30) NOT NULL COMMENT '处理状态：OPEN=待处理，RESOLVED=处理完成，REJECTED=无需处理；历史IN_REVIEW归入待处理';

UPDATE alembic_version SET version_num='p5e9a718bd04' WHERE alembic_version.version_num = 'o4d8f607ac93';
