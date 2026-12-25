-- 2026-12-25 实时面试质量指标：s8cd741fb32 -> t9de852ac43。
-- 新增无内容的延迟与异常采样表；含中文注释，不存储音视频、回答或密钥。
-- 与Alembic upgrade head二选一；执行前备份。
SET NAMES utf8mb4;

-- Running upgrade s8cd741fb32 -> t9de852ac43

CREATE TABLE interview_realtime_metrics (
    id VARCHAR(36) NOT NULL COMMENT '实时质量采样记录ID，UUID',
    created_at DATETIME(6) NOT NULL COMMENT '服务端接收采样时间，UTC',
    user_id BIGINT NOT NULL COMMENT '面试所属用户数字UID，关联users.id',
    interview_id VARCHAR(36) NOT NULL COMMENT '模拟面试流程ID，关联interviews.id',
    turn_id VARCHAR(36) COMMENT '关联正式问答轮次interview_turns.id；连接级事件可为空',
    sample_id VARCHAR(96) NOT NULL COMMENT '客户端稳定采样编号；同一用户重复上报此编号只记录一次',
    response_id VARCHAR(96) COMMENT '本次AI响应编号，用于区分已取消或迟到的音频与文本；可为空',
    client VARCHAR(16) NOT NULL COMMENT '采样来源：WEB=网页，WECHAT=微信小程序，SERVER=服务端',
    event VARCHAR(32) NOT NULL COMMENT '事件：TURN_SWITCH=回答结束到播放开始，MODEL_WAIT=模型等待，PLAYBACK_STALL=播放卡顿，RECONNECT=连接恢复，VIDEO_DEGRADED=录像降级，BOUNDARY_FEEDBACK=用户标注判停结果',
    duration_ms INTEGER COMMENT '该事件客户端测得的耗时，单位毫秒；无耗时信息时为空',
    outcome VARCHAR(16) NOT NULL COMMENT '事件结果：OK=成功，TIMEOUT=超时，ERROR=异常，CANCELLED=取消，INCORRECT=用户标注误判',
    PRIMARY KEY (id),
    CONSTRAINT uq_realtime_metric_owner_sample UNIQUE (user_id, sample_id),
    FOREIGN KEY(user_id) REFERENCES users (id),
    FOREIGN KEY(interview_id) REFERENCES interviews (id),
    FOREIGN KEY(turn_id) REFERENCES interview_turns (id)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='实时面试延迟与异常采样；客户端自报与真实样本标注分开统计，不保存原始音视频、回答文本或密钥' COLLATE utf8mb4_0900_bin;

CREATE INDEX ix_realtime_metric_interview ON interview_realtime_metrics (interview_id, turn_id);

CREATE INDEX ix_realtime_metric_window ON interview_realtime_metrics (created_at, client, event);

ALTER TABLE interview_turns MODIFY turn_type VARCHAR(24) NOT NULL COMMENT '题目类型：QUESTION=主问题，FOLLOW_UP=追问，CLARIFICATION=澄清，SUPPLEMENT=用户主动补充上一轮回答，按原问题合并上下文且保留独立回答证据';

UPDATE alembic_version SET version_num='t9de852ac43' WHERE alembic_version.version_num = 's8cd741fb32';
