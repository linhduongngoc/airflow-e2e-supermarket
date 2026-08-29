TRUNCATE TABLE silver.supermarket_sales_clean;


-- Bước làm sạch và ép kiểu dữ liệu.
WITH typed AS (
    SELECT
        source_row_number,
        NULLIF(TRIM(invoice_id), '') AS invoice_id,
        NULLIF(TRIM(branch), '') AS branch,
        NULLIF(TRIM(city), '') AS city,
        NULLIF(TRIM(customer_type), '') AS customer_type,
        NULLIF(TRIM(gender), '') AS gender,
        NULLIF(TRIM(product_line), '') AS product_line,
        NULLIF(TRIM(unit_price), '')::numeric(12, 2) AS unit_price,
        NULLIF(TRIM(quantity), '')::integer AS quantity,
        NULLIF(TRIM(tax_5_percent), '')::numeric(12, 4) AS tax_5_percent,
        NULLIF(TRIM(total), '')::numeric(14, 4) AS total,
        NULLIF(TRIM(date), '')::timestamp::date AS transaction_date,
        NULLIF(TRIM(time), '')::time AS transaction_time,
        NULLIF(TRIM(payment), '') AS payment,
        NULLIF(TRIM(cogs), '')::numeric(14, 4) AS cogs,
        NULLIF(TRIM(gross_margin_percentage), '')::numeric(12, 6) AS gross_margin_percentage,
        NULLIF(TRIM(gross_income), '')::numeric(14, 4) AS gross_income,
        NULLIF(TRIM(rating), '')::numeric(4, 2) AS rating,
        source_file,
        source_sheet,
        ROW_NUMBER() OVER (
            PARTITION BY NULLIF(TRIM(invoice_id), '')
            ORDER BY source_row_number
        ) AS duplicate_rank
    FROM bronze.supermarket_sales_raw
),


validated AS (
    SELECT *
    FROM typed
    WHERE duplicate_rank = 1
      AND invoice_id IS NOT NULL
      AND branch IS NOT NULL
      AND city IS NOT NULL
      AND product_line IS NOT NULL
      AND unit_price IS NOT NULL
      AND quantity IS NOT NULL
      AND tax_5_percent IS NOT NULL
      AND total IS NOT NULL
      AND transaction_date IS NOT NULL
      AND transaction_time IS NOT NULL
      AND cogs IS NOT NULL
      AND gross_income IS NOT NULL
      AND quantity > 0
      AND total >= 0
      AND gross_income >= 0
      AND (rating IS NULL OR rating BETWEEN 0 AND 10)
),


violations AS (
    SELECT COUNT(*) AS invalid_row_count
    FROM typed
    WHERE duplicate_rank = 1
      AND (
          invoice_id IS NULL
          OR branch IS NULL
          OR city IS NULL
          OR product_line IS NULL
          OR unit_price IS NULL
          OR quantity IS NULL
          OR tax_5_percent IS NULL
          OR total IS NULL
          OR transaction_date IS NULL
          OR transaction_time IS NULL
          OR cogs IS NULL
          OR gross_income IS NULL
          OR quantity <= 0
          OR total < 0
          OR gross_income < 0
          OR (rating IS NOT NULL AND rating NOT BETWEEN 0 AND 10)
      )
),
guard AS (
    SELECT CASE
        WHEN invalid_row_count > 0 THEN 1 / 0
        ELSE 1
    END AS ok
    FROM violations
)
INSERT INTO silver.supermarket_sales_clean (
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
    transaction_date,
    transaction_time,
    payment,
    cogs,
    gross_margin_percentage,
    gross_income,
    rating,
    source_row_number,
    source_file,
    source_sheet,
    dag_run_id,
    processed_at
)
SELECT
    v.invoice_id,
    v.branch,
    v.city,
    v.customer_type,
    v.gender,
    v.product_line,
    v.unit_price,
    v.quantity,
    v.tax_5_percent,
    v.total,
    v.transaction_date,
    v.transaction_time,
    v.payment,
    v.cogs,
    v.gross_margin_percentage,
    v.gross_income,
    v.rating,
    v.source_row_number,
    v.source_file,
    v.source_sheet,
    :dag_run_id,
    NOW()
FROM validated v
CROSS JOIN guard;
