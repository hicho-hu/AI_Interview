"""Portable, additive MySQL data patch for STARTER_TRIAL; no schema or other SKU changes."""

import argparse
from pathlib import Path

from app.modules.billing.catalog import product_inputs
from app.modules.billing.trial_catalog import TRIAL_CODE
from scripts.export_initial_data_sql import json_credits, sql_string


def render_trial_sql():
    plan = next(r for r in product_inputs() if r.code == TRIAL_CODE)
    return f"""-- 2026-12-13 新增9.9元新手体验包；仅新增商品数据，不修改表结构、其他套餐、订单和已购权益。
-- 需要已部署新用户首单限制（n3c7e5f69b82及之后）并已有启用的超级管理员。
-- 单连接执行，遇错停止并ROLLBACK；不使用mysql --force。已有此SKU任何版本时跳过，避免覆盖管台运营配置。
SET NAMES utf8mb4;
START TRANSACTION;
SET @trial_admin_id = NULL;
SELECT id INTO @trial_admin_id FROM admin_users
WHERE `role`='SUPER_ADMIN' AND status='ACTIVE' ORDER BY created_at, id LIMIT 1 FOR UPDATE;
SET @trial_insert = (@trial_admin_id IS NOT NULL AND NOT EXISTS(SELECT 1 FROM product_skus WHERE code='{TRIAL_CODE}'));
SET @trial_product_id = UUID();
SET @trial_now = UTC_TIMESTAMP(6);
INSERT INTO product_skus (
    id, created_at, updated_at, code, version, name, kind, amount_minor, original_minor,
    credits, validity_days, currency, description, status, created_by, published_at,
    interview_credits, vip_days, new_user_only, new_user_window_days
)
SELECT @trial_product_id, @trial_now, @trial_now, '{TRIAL_CODE}', 1,
       {sql_string(plan.name)}, {sql_string(plan.kind)}, {plan.amount_minor}, {plan.original_minor},
       {plan.credits}, {plan.validity_days}, 'CNY', {sql_string(plan.description)}, 'PUBLISHED',
       @trial_admin_id, @trial_now, {json_credits(plan.interview_credits)}, {plan.vip_days}, 1, {plan.new_user_window_days}
WHERE @trial_insert;
SET @trial_created = ROW_COUNT();
INSERT INTO admin_audit_logs (
    id, created_at, updated_at, admin_id, action, resource_id, reason, result, ip, request_id
)
SELECT UUID(), @trial_now, @trial_now, @trial_admin_id, 'PRODUCT_PUBLISHED', @trial_product_id,
       '新增9.9元新手体验包：1天VIP及三种模拟面试各1次', 'SUCCESS', 'sql', 'starter-trial-20261213'
WHERE @trial_created=1;
COMMIT;
SELECT CASE WHEN @trial_admin_id IS NULL THEN 'MISSING_ACTIVE_SUPER_ADMIN'
            WHEN @trial_created=1 THEN 'CREATED' ELSE 'EXISTING_SKU_PRESERVED' END AS result,
       code, name, amount_minor, vip_days, interview_credits, new_user_only, new_user_window_days, status
FROM (SELECT 1) AS probe LEFT JOIN product_skus ON code='{TRIAL_CODE}';
"""


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--output", type=Path)
    args = parser.parse_args()
    sql = render_trial_sql()
    if args.output:
        args.output.parent.mkdir(parents=True, exist_ok=True)
        args.output.write_text(sql)
    else:
        print(sql, end="")


if __name__ == "__main__":
    main()
