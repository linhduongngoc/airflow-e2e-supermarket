from __future__ import annotations

import sys

from sqlalchemy import text

from common import db_transaction, execute_sql_file, get_engine, setup_logging


LOGGER = setup_logging("build_gold")


def main(dag_run_id: str) -> None:
    engine = get_engine()
    with db_transaction(engine) as conn:
        silver_count = conn.execute(text("SELECT COUNT(*) FROM silver.supermarket_sales_clean")).scalar_one()
        if silver_count == 0:
            raise ValueError("Silver table is empty. Run transform_silver first.")

        LOGGER.info("Running SQL build for Gold from silver rows=%s", silver_count)
        execute_sql_file(conn, "03_build_gold.sql", dag_run_id=dag_run_id)
        gold_count = conn.execute(text("SELECT COUNT(*) FROM gold.supermarket_sales")).scalar_one()

    LOGGER.info("Gold build completed rows=%s", gold_count)


if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else "manual")
