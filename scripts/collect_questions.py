"""Configure, start, run or inspect the durable Chinese big-tech collection goal."""

import argparse
import json
from pathlib import Path

from app.modules.question_collection import QuestionCollectionService
from app.runtime import Runtime


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("action", choices=["start", "run", "status", "repair", "channels", "publish-pending"])
    parser.add_argument("--target", type=int, default=5001)
    parser.add_argument("--interval", type=int, default=300)
    parser.add_argument("--batch-sources", type=int, default=3)
    parser.add_argument("--no-discovery", action="store_true")
    parser.add_argument("--crawl", action="store_true", help="channels 登记后立即同步这批渠道")
    parser.add_argument("--export-sql", type=Path, help="channels 导出公开来源、题目和岗位数据")
    args = parser.parse_args()
    parser.error("target、interval或batch-sources超出范围") if not (
        args.target > 0 and args.interval >= 60 and 1 <= args.batch_sources <= 30) else None
    rt = Runtime()
    service = QuestionCollectionService(rt)
    try:
        if args.action == "publish-pending":
            from app.modules.question_publication import publish_pending_questions

            result = publish_pending_questions(rt)
        elif args.action == "channels":
            from app.modules.question_channels import setup_channels

            with rt.db.session() as db:
                sources = setup_channels(db)
            result = {"channels": [{"id":s["id"], "name":s["name"], "permission":s["permission_status"]}
                                   for s in sources]}
            if args.crawl:
                from app.modules.question_bank import QuestionBankService

                result["runs"] = []
                for source in sources:
                    if source["enabled"]:
                        with rt.db.session() as db:
                            result["runs"].append(QuestionBankService(db, rt.settings.github_token,
                                auto_publish=rt.settings.question_collection_auto_publish).crawl_source(source, "MANUAL"))
            if args.export_sql:
                from scripts.export_question_channel_sql import export_channels

                with rt.db.session() as db:
                    result["sql"] = export_channels(db, [s["id"] for s in sources], args.export_sql)
        elif args.action == "start":
            service.configure(args.target,args.interval,args.batch_sources,not args.no_discovery)
            snapshot = service.restrict_english()
            if snapshot:
                audit = Path("var/run/question-bank")
                audit.mkdir(parents=True,exist_ok=True)
                (audit/"english-offline-snapshot.json").write_text(json.dumps(snapshot,ensure_ascii=False,indent=2))
                ids = ",\n    ".join("'" + row["id"].replace("'","''") + "'" for row in snapshot)
                Path("docs/sql/update_20261118_restrict_english_questions_mysql.sql").write_text(
                    "-- 本次英文题目下线；保留题目及原审核状态，可按快照恢复。\nSET NAMES utf8mb4;\n"
                    "UPDATE question_items SET status='RESTRICTED',updated_at=UTC_TIMESTAMP(6) WHERE status='ACTIVE' AND id IN (\n    " + ids + "\n);\n")
                (audit/"rollback_english_offline.sql").write_text(
                    "-- 仅恢复本次下线状态，不变更正文、公司、岗位及审核结果。\n"
                    "UPDATE question_items SET status='ACTIVE',updated_at=UTC_TIMESTAMP(6) WHERE status='RESTRICTED' AND id IN (\n    " + ids + "\n);\n")
            from app.workers.celery_app import collect_question_target

            task = collect_question_target.delay(force=True)
            result = {"task_id":task.id,"offlined_english_count":len(snapshot),"job":service.status()}
        elif args.action == "repair":
            from app.modules.question_catalog_repair import repair_pending_catalog

            result = repair_pending_catalog(rt)
        elif args.action == "run":
            result = service.run_cycle(force=True)
        else:
            result = service.status()
        print(json.dumps(result,ensure_ascii=False,default=str,indent=2))
    finally:
        rt.db.engine.dispose()


if __name__ == "__main__":
    main()
