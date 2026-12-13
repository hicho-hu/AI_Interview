"""Check SMS configuration or read-only Aliyun sign/template discovery; never send an SMS."""

import argparse
import json

from app.core.config import Settings
from app.modules.messaging.management import SMSManagementService
from app.modules.messaging.service import SMSService
from app.providers.sms import AliyunSMS
from app.runtime import Runtime


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--env-file", default=".env")
    parser.add_argument("--probe", action="store_true", help="只读查询阿里云签名/模板，不发送短信")
    parser.add_argument("--environment-only", action="store_true", help="仅检查旧式环境单模板配置，不读取项目数据库")
    args = parser.parse_args()
    settings = Settings(_env_file=args.env_file)
    if args.environment_only:
        result = SMSService(settings).status(probe=args.probe)
    else:
        runtime = Runtime(settings)
        try:
            with runtime.db.session() as db:
                result = SMSManagementService(runtime, db).view()
            if args.probe:
                result["cloud_probe"] = AliyunSMS(settings).account_assets()
        finally:
            runtime.db.engine.dispose()
    print(json.dumps(result, ensure_ascii=False, indent=2))
    return 1 if result.get("error") else 0


if __name__ == "__main__":
    raise SystemExit(main())
