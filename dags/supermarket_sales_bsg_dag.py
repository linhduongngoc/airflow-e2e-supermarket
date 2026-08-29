
from __future__ import annotations

from datetime import datetime, timedelta

from airflow import DAG
from airflow.operators.bash import BashOperator


DEFAULT_ARGS = {
    "owner": "data-engineering",
    "depends_on_past": False,
    "retries": 2,
    "retry_delay": timedelta(minutes=2),
}


with DAG(
    dag_id="supermarket_sales_bronze_silver_gold",
    description="E2E Bronze/Silver/Gold pipeline for supermarket sales analytics.",
    default_args=DEFAULT_ARGS,
    start_date=datetime(2026, 1, 1),
    schedule_interval=None,
    catchup=False,
    max_active_runs=1,
    tags=["supermarket", "bronze-silver-gold", "e2e"],
) as dag:
    ingest_bronze = BashOperator(
        task_id="ingest_bronze",
        bash_command="python /opt/airflow/dags/scripts/ingest_bronze.py '{{ dag_run.run_id }}'",
    )

    transform_silver = BashOperator(
        task_id="transform_silver",
        bash_command="python /opt/airflow/dags/scripts/transform_silver.py '{{ dag_run.run_id }}'",
    )

    build_gold = BashOperator(
        task_id="build_gold",
        bash_command="python /opt/airflow/dags/scripts/build_gold.py '{{ dag_run.run_id }}'",
    )

    validate_gold = BashOperator(
        task_id="validate_gold",
        bash_command="python /opt/airflow/dags/scripts/validate_gold.py '{{ dag_run.run_id }}'",
    )

    ingest_bronze >> transform_silver >> build_gold >> validate_gold
