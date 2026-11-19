"""Gracefully reload only the API/Worker/Beat processes managed by start_local."""

import json
import os
import signal
import time

from scripts.start_local import STATE, main, matches


def restart():
    state = json.loads(STATE.read_text()) if STATE.exists() else {}
    for role in ("beat", "sync", "collector", "worker", "api"):
        pid = state.get(role, {}).get("pid")
        if not matches(pid, role):
            continue
        print(f"正在平滑停止 {role}（PID {pid}）", flush=True)
        os.kill(pid, signal.SIGTERM)
        deadline = time.monotonic() + 55
        while matches(pid, role):
            if time.monotonic() >= deadline:
                raise RuntimeError(f"{role} 仍在完成当前任务，请稍后再次执行重启")
            time.sleep(0.2)
    return main()


if __name__ == "__main__":
    raise SystemExit(restart())
