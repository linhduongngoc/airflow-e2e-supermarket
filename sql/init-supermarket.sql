CREATE DATABASE supermarket;

\connect supermarket

CREATE SCHEMA IF NOT EXISTS bronze;
CREATE SCHEMA IF NOT EXISTS silver;
CREATE SCHEMA IF NOT EXISTS gold;

CREATE TABLE IF NOT EXISTS bronze.supermarket_sales_raw (
    source_row_number integer,
    invoice_id text,
    branch text,
    city text,
    customer_type text,
    gender text,
    product_line text,
    unit_price text,
    quantity text,
    tax_5_percent text,
    total text,
    date text,
    time text,
    payment text,
    cogs text,
    gross_margin_percentage text,
    gross_income text,
    rating text,
    source_file text,
    source_sheet text,
    dag_run_id text,
    ingested_at timestamptz
);

CREATE TABLE IF NOT EXISTS silver.supermarket_sales_clean (
    invoice_id text PRIMARY KEY,
    branch text NOT NULL,
    city text NOT NULL,
    customer_type text,
    gender text,
    product_line text NOT NULL,
    unit_price numeric(12, 2) NOT NULL,
    quantity integer NOT NULL,
    tax_5_percent numeric(12, 4) NOT NULL,
    total numeric(14, 4) NOT NULL,
    transaction_date date NOT NULL,
    transaction_time time NOT NULL,
    payment text,
    cogs numeric(14, 4) NOT NULL,
    gross_margin_percentage numeric(12, 6),
    gross_income numeric(14, 4) NOT NULL,
    rating numeric(4, 2),
    source_row_number integer,
    source_file text,
    source_sheet text,
    dag_run_id text,
    processed_at timestamptz
);

CREATE TABLE IF NOT EXISTS gold.supermarket_sales (
    branch text NOT NULL,
    product_line text NOT NULL,
    transaction_count integer NOT NULL,
    revenue numeric(14, 4) NOT NULL,
    gross_profit numeric(14, 4) NOT NULL,
    gross_margin numeric(12, 6),
    median_rating numeric(4, 2),
    revenue_band text NOT NULL,
    profit_band text NOT NULL,
    rating_band text NOT NULL,
    segment text NOT NULL,
    segment_meaning text NOT NULL,
    published_at timestamptz NOT NULL,
    dag_run_id text,
    PRIMARY KEY (branch, product_line)
);
