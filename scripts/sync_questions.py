"""Configure, inspect or deliver public local catalog batches to a cloud receiver."""

import argparse
import json
import os
import secrets
from pathlib import Path

from dotenv import dotenv_values, set_key

from app.core.config import Settings
from app.modules.question_sync import QuestionSyncSender
from app.providers.question_sync import endpoint_url
from app.runtime import Runtime

ROOT = Path(__file__).resolve().parents[1]


def setup(url):
    settings = Settings()
    endpoint = endpoint_url(url, settings.environment)
    token = settings.question_sync_token or secrets.token_urlsafe(48)
    if len(token) < 32:
        raise ValueError("已有同步凭证长度不足32字符，请在本地环境配置中更新")
    client_id = settings.question_sync_client_id
    local = {
        "QUESTION_COLLECTION_ENABLED": "true",
        "QUESTION_SYNC_ENABLED": "true",
        "QUESTION_SYNC_URL": url,
        "QUESTION_SYNC_CLIENT_ID": client_id,
        "QUESTION_SYNC_TOKEN": token,
    }
    for name in (".env", ".env.dev"):
        path = ROOT / name
        if path.exists():
            for key, value in local.items():
                set_key(path, key, value)
            path.chmod(0o600)
    prod = ROOT / ".env.prod"
    production_values = dotenv_values(prod) if prod.exists() else {}
    keys = json.loads(production_values.get("QUESTION_SYNC_RECEIVE_KEYS") or "{}")
    keys[client_id] = token
    cloud = {
        "QUESTION_COLLECTION_ENABLED": "false",
        "QUESTION_SYNC_ENABLED": "false",
        "QUESTION_SYNC_RECEIVE_KEYS": json.dumps(keys, separators=(",", ":")),
        "QUESTION_SYNC_AUTO_APPROVE": production_values.get("QUESTION_SYNC_AUTO_APPROVE") or "true",
    }
    private = ROOT / "var/run/question-sync"
    private.mkdir(parents=True, exist_ok=True)
    private.chmod(0o700)
    receiver_env = private / "cloud-receiver.env"
    fd = os.open(receiver_env, os.O_CREAT | os.O_TRUNC | os.O_WRONLY, 0o600)
    with os.fdopen(fd, "w") as handle:
        handle.write("# 仅合并这些配置到云端.env；不要覆盖云端数据库或业务加密密钥。\n")
    for key, value in cloud.items():
        set_key(receiver_env, key, value)
    receiver_env.chmod(0o600)
    if prod.exists():
        for key, value in cloud.items():
            set_key(prod, key, value)
        prod.chmod(0o600)
    return {
        "endpoint": endpoint,
        "client_id": client_id,
        "receiver_config": str(receiver_env),
        "status": "LOCAL_CONFIGURED_CLOUD_DEPLOYMENT_REQUIRED",
    }


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("action", choices=["setup", "status", "run"])
    parser.add_argument("--url", default="")
    parser.add_argument("--max-batches", type=int, default=5)
    args = parser.parse_args()
    if args.action == "setup":
        if not args.url:
            parser.error("setup需要--url")
        print(json.dumps(setup(args.url), ensure_ascii=False, indent=2))
        return
    if not 1 <= args.max_batches <= 200:
        parser.error("max-batches范围为1至200")
    rt = Runtime()
    try:
        sender = QuestionSyncSender(rt)
        if args.action == "status":
            print(json.dumps(sender.status(), ensure_ascii=False, default=str, indent=2))
        else:
            for _ in range(args.max_batches):
                result = sender.run_once(force=True)
                print(json.dumps(result, ensure_ascii=False), flush=True)
                if result["status"] != "ACKED":
                    break
    finally:
        rt.db.engine.dispose()


if __name__ == "__main__":
    main()
