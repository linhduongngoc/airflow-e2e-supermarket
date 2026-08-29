from __future__ import annotations

import os
import sys
from datetime import datetime, timezone
from pathlib import Path

import pandas as pd
from sqlalchemy import text

from common import db_transaction, get_engine, setup_logging

LOGGER = setup_logging("ingest_bronze")

COLUMN_MAP = {
    "Invoice ID": "invoice_id",
    "Branch": "branch",
    "City": "city",
    "Customer type": "customer_type",
    "Gender": "gender",
    "Product line": "product_line",
    "Unit price": "unit_price",
    "Quantity": "quantity",
    "Tax 5%": "tax_5_percent",
    "Total": "total",
    "Date": "date",
    "Time": "time",
    "Payment": "payment",
    "cogs": "cogs",
    "gross margin percentage": "gross_margin_percentage",
    "gross income": "gross_income",
    "Rating": "rating",
}



def batched(records: list[dict], size: int = 500):
    for start in range(0, len(records), size):
        yield records[start : start + size]




def main(dag_run_id: str) -> None:

    source_path = Path(os.environ.get("SOURCE_XLSX_PATH", "/opt/airflow/data/raw/Supermarket_sales.xlsx"))
    sheet_name = os.environ.get("SOURCE_SHEET_NAME", "supermarket_sales")

    if not source_path.exists():
        raise FileNotFoundError(f"Source Excel file not found: {source_path}")

    LOGGER.info("Reading source file=%s sheet=%s", source_path, sheet_name)
    df = pd.read_excel(source_path, sheet_name=sheet_name, dtype=object)

    missing_columns = sorted(set(COLUMN_MAP) - set(df.columns))
  
    if missing_columns:
        raise ValueError(f"Source file is missing required columns: {missing_columns}")

  
    df = df[list(COLUMN_MAP.keys())].rename(columns=COLUMN_MAP)
    
    df.insert(0, "source_row_number", range(1, len(df) + 1))

   
    df["source_file"] = source_path.name
    df["source_sheet"] = sheet_name
    df["dag_run_id"] = dag_run_id
    df["ingested_at"] = datetime.now(timezone.utc)


    for col in COLUMN_MAP.values():
        df[col] = df[col].astype(str).where(df[col].notna(), None)



    engine = get_engine()
    with db_transaction(engine) as conn:  
        LOGGER.info("Replacing bronze.supermarket_sales_raw with %s rows", len(df))
        conn.execute(text("TRUNCATE TABLE bronze.supermarket_sales_raw"))
        insert_sql = text(
            """
            INSERT INTO bronze.supermarket_sales_raw (
                source_row_number,
                invoice_id,
                branch,
                city,
                customer_type,
                gender,
                product_line,
                unit_price,
                quantity,
                tax_5_percent,
                total,
                date,
                time,
                payment,
                cogs,
                gross_margin_percentage,
                gross_income,
                rating,
                source_file,
                source_sheet,
                dag_run_id,
                ingested_at
            )
            VALUES (
                :source_row_number,
                :invoice_id,
                :branch,
                :city,
                :customer_type,
                :gender,
                :product_line,
                :unit_price,
                :quantity,
                :tax_5_percent,
                :total,
                :date,
                :time,
                :payment,
                :cogs,
                :gross_margin_percentage,
                :gross_income,
                :rating,
                :source_file,
                :source_sheet,
                :dag_run_id,
                :ingested_at
            )
            """
        )
        records = df.to_dict(orient="records")
        for batch in batched(records):
            conn.execute(insert_sql, batch)

    LOGGER.info("Bronze ingest completed rows=%s", len(df))


if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else "manual")
