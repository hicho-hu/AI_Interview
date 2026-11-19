-- 2026-11-18 真题复盘后台任务与五星体验评价：j9e3a1b25748 -> k0f4b2c36859。
-- 新增体验评价表与实操复盘任务关联，既有回答和报告保留。
-- 执行前停止API/Worker/Beat并备份；与alembic upgrade head二选一，执行一次。
SET NAMES utf8mb4;

-- Running upgrade j9e3a1b25748 -> k0f4b2c36859

CREATE TABLE experience_feedback (
    id VARCHAR(36) NOT NULL COMMENT '面试体验评价ID（UUID）',
    user_id BIGINT NOT NULL COMMENT '评价所属用户数字ID，关联users.id；仅面试本人可提交及修改',
    interview_id VARCHAR(36) COMMENT '模拟面试ID，关联interviews.id；与practice_session_id二选一，每场仅一份评价',
    practice_session_id VARCHAR(36) COMMENT '单题实操作答会话ID，关联question_practice_sessions.id；再次作答按新会话独立评价',
    question_quality INTEGER NOT NULL COMMENT '题目质量星级：1星最低、5星最高；用户主观体验评价，不参与AI能力评分',
    followup_experience INTEGER NOT NULL COMMENT '追问体验星级：1星最低、5星最高；用户主观体验评价，不参与AI能力评分',
    pacing INTEGER NOT NULL COMMENT '节奏安排星级：1星最低、5星最高；用户主观体验评价，不参与AI能力评分',
    interaction INTEGER NOT NULL COMMENT '交互流畅度星级：1星最低、5星最高；用户主观体验评价，不参与AI能力评分',
    overall INTEGER NOT NULL COMMENT '整体满意度星级：1星最低、5星最高；用户主观体验评价，不参与AI能力评分',
    comment_encrypted LONGTEXT COMMENT '加密的用户补充建议；选填，最多1000字符；仅本人及有反馈权限的管理员可读',
    created_at DATETIME(6) NOT NULL COMMENT '首次提交评价时间（UTC）',
    updated_at DATETIME(6) NOT NULL COMMENT '最后修改评价时间（UTC）',
    PRIMARY KEY (id),
    CONSTRAINT ck_experience_one_resource CHECK ((interview_id IS NOT NULL AND practice_session_id IS NULL) OR (interview_id IS NULL AND practice_session_id IS NOT NULL)),
    CONSTRAINT ck_experience_question_quality_stars CHECK (question_quality BETWEEN 1 AND 5),
    CONSTRAINT ck_experience_followup_experience_stars CHECK (followup_experience BETWEEN 1 AND 5),
    CONSTRAINT ck_experience_pacing_stars CHECK (pacing BETWEEN 1 AND 5),
    CONSTRAINT ck_experience_interaction_stars CHECK (interaction BETWEEN 1 AND 5),
    CONSTRAINT ck_experience_overall_stars CHECK (overall BETWEEN 1 AND 5),
    FOREIGN KEY(user_id) REFERENCES users (id),
    UNIQUE (interview_id),
    FOREIGN KEY(interview_id) REFERENCES interviews (id),
    UNIQUE (practice_session_id),
    FOREIGN KEY(practice_session_id) REFERENCES question_practice_sessions (id)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='用户提交的五维1至5星面试体验评价，覆盖模拟面试及单题实操；与AI复盘评分分离，支持幂等修改' COLLATE utf8mb4_0900_bin;

CREATE INDEX ix_experience_feedback_user_id ON experience_feedback (user_id);

ALTER TABLE question_practice_sessions ADD COLUMN report_task_id VARCHAR(36) COMMENT '当前单题复盘生成任务ID，关联outbox_events.id；重试沿用任务，重新生成创建新任务';

ALTER TABLE question_practice_sessions ADD CONSTRAINT fk_practice_report_task FOREIGN KEY(report_task_id) REFERENCES outbox_events (id);

ALTER TABLE question_practice_sessions MODIFY status VARCHAR(24) NOT NULL COMMENT '会话状态：IN_PROGRESS=作答中，FINISHING=后台生成复盘，REPORT_FAILED=复盘失败可重试，COMPLETED=已评分，CANCELLED=已清除；统一状态机迁移';

UPDATE alembic_version SET version_num='k0f4b2c36859' WHERE alembic_version.version_num = 'j9e3a1b25748';
