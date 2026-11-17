-- 公开用户数字UID增量迁移：e913c5ab7d20 -> f5a9d2c71304。
-- 停止 API / Worker / Beat 后执行；MySQL DDL 会隐式提交。
-- 已有用户按 created_at、id 分配10000000起的UID；保留原主键、外键、令牌和文件路径。
-- 与 alembic upgrade head 选择一种；执行一次，不用于已有UID结构。
SET NAMES utf8mb4;

-- Running upgrade e913c5ab7d20 -> f5a9d2c71304

CREATE TABLE user_uid_sequences (
    name VARCHAR(32) NOT NULL COMMENT '编号序列名称；users=公开用户UID序列',
    next_uid BIGINT NOT NULL COMMENT '下一次分配的公开用户UID，初始10000000；与用户创建在同一事务中递增',
    PRIMARY KEY (name)
)ENGINE=InnoDB CHARSET=utf8mb4 COMMENT='公开用户UID分配序列；数据库行锁保证多进程并发注册不重复，不依赖Redis' COLLATE utf8mb4_0900_bin;

ALTER TABLE users ADD COLUMN uid BIGINT COMMENT '公开用户编号：从10000000开始按分配顺序递增，唯一且不复用；内部关联仍使用users.id';

UPDATE users AS u INNER JOIN (SELECT id, 9999999 + ROW_NUMBER() OVER (ORDER BY created_at, id) AS assigned_uid FROM users) AS numbered ON u.id = numbered.id SET u.uid = numbered.assigned_uid WHERE u.uid IS NULL;

INSERT INTO user_uid_sequences (name, next_uid) SELECT 'users', COALESCE(MAX(uid) + 1, 10000000) FROM users HAVING NOT EXISTS (SELECT 1 FROM user_uid_sequences WHERE name = 'users');

ALTER TABLE users MODIFY uid BIGINT NOT NULL COMMENT '公开用户编号：从10000000开始按分配顺序递增，唯一且不复用；内部关联仍使用users.id';

CREATE UNIQUE INDEX ux_users_uid ON users (uid);

UPDATE alembic_version SET version_num='f5a9d2c71304' WHERE alembic_version.version_num = 'e913c5ab7d20';
