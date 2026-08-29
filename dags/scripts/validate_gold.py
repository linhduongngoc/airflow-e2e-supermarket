
"""
validate_gold.py: task cuối của DAG, 
dùng để kiểm tra bảng Gold có khớp với Silver không. 
Nó gọi 04_validate_gold.sql; 
nếu SQL trả về dòng lỗi thì task fail, 
nếu không có lỗi thì log “Gold validation passed”."""

from __future__ import annotations

import sys

from common import db_transaction, execute_sql_file, get_engine, setup_logging


# Task cuối của pipeline: kiểm tra Gold có khớp với Silver trước khi coi báo cáo là hợp lệ.
LOGGER = setup_logging("validate_gold")


def main(dag_run_id: str) -> None:
    # Kết nối tới Postgres database supermarket.
    engine = get_engine()

    # Chạy validation trong transaction; nếu phát hiện lỗi thì rollback và fail task.
    with db_transaction(engine) as conn:
        LOGGER.info("Running SQL validation for Gold dag_run_id=%s", dag_run_id)

        # SQL này reconcile Revenue, Gross Profit, Transaction Count giữa Silver và Gold.
        # Nếu query trả về dòng nào, nghĩa là có check bị fail.
        failures = execute_sql_file(conn, "04_validate_gold.sql", dag_run_id=dag_run_id).mappings().all()
        if failures:
            failure_details = [dict(row) for row in failures]
            raise ValueError(f"Gold validation failed: {failure_details}")

    # Không có failure row nghĩa là Gold đã pass validation.
    LOGGER.info("Gold validation passed for dag_run_id=%s", dag_run_id)


if __name__ == "__main__":
    # Airflow truyền dag_run_id vào script; chạy thủ công thì dùng "manual".
    main(sys.argv[1] if len(sys.argv) > 1 else "manual")
