"""Register company sources and backfill position bindings using the configured database."""

import argparse
import json

from app.core.config import Settings
from app.db.repository import Database
from app.modules.question_bank_catalog import backfill_positions, setup_catalog


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "--reclassify-positions",
        action="store_true",
        help="显式重新分类已有岗位关联；会覆盖手工维护的岗位关系",
    )
    args = parser.parse_args()
    database = Database(Settings())
    try:
        with database.session() as db:
            sources = setup_catalog(db)
            updated = backfill_positions(db, force=args.reclassify_positions)
        print(
            json.dumps(
                {"sources": sources, "questions_with_position_bindings_updated": updated}, ensure_ascii=False
            )
        )
    finally:
        database.engine.dispose()


if __name__ == "__main__":
    main()
