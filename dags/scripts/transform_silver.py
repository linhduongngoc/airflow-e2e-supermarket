from __future__ import annotations

import sys

from sqlalchemy import text

from common import db_transaction, execute_sql_file, get_engine, setup_logging


LOGGER = setup_logging("transform_silver")


def main(dag_run_id: str) -> None:
    engine = get_engine()
    with db_transaction(engine) as conn:
        bronze_count = conn.execute(text("SELECT COUNT(*) FROM bronze.supermarket_sales_raw")).scalar_one()
        if bronze_count == 0:
            raise ValueError("Bronze table is empty. Run ingest_bronze first.")

        LOGGER.info("Running SQL transform for Silver from bronze rows=%s", bronze_count)
        execute_sql_file(conn, "02_transform_silver.sql", dag_run_id=dag_run_id)
        silver_count = conn.execute(text("SELECT COUNT(*) FROM silver.supermarket_sales_clean")).scalar_one()

    LOGGER.info("Silver transform completed rows=%s", silver_count)


if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else "manual")
