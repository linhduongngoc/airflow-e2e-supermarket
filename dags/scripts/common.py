from __future__ import annotations

import logging
import os
from contextlib import contextmanager
from pathlib import Path

from sqlalchemy import create_engine, text


def setup_logging(name: str) -> logging.Logger:
    logging.basicConfig(
        level=logging.INFO,
        format="%(asctime)s %(levelname)s [%(name)s] %(message)s",  
    )
    return logging.getLogger(name)
#2026-08-29 12:12:15,573 INFO [validate_gold] Gold validation passed ...


#Tạo SQLAlchemy database engine, tức kết nối tới database.
def get_engine():
    conn = os.environ.get("DATA_DB_CONN")
    if not conn:
        raise RuntimeError("DATA_DB_CONN environment variable is required.")
    return create_engine(conn, future=True)


def read_sql_file(filename: str) -> str:
    candidates = [
        Path("/opt/airflow/sql") / filename,
        Path(__file__).resolve().parents[2] / "sql" / filename,
        Path(__file__).resolve().parents[3] / "sql" / filename,
    ]
    for path in candidates:
        if path.exists():
            return path.read_text(encoding="utf-8")
    raise FileNotFoundError(f"SQL file not found: {filename}")


def execute_sql_file(conn, filename: str, **params):
    sql = read_sql_file(filename)
    return conn.execute(text(sql), params)


@contextmanager
def db_transaction(engine):
    conn = engine.connect()
    trans = conn.begin()
    try:
        yield conn
        trans.commit()
    except Exception:
        trans.rollback()
        raise
    finally:
        conn.close()
