TRUNCATE TABLE gold.supermarket_sales;

WITH gold_base AS (
    SELECT
        branch,
        product_line,
        COUNT(*)::integer AS transaction_count,
        SUM(total)::numeric(14, 4) AS revenue,
        SUM(gross_income)::numeric(14, 4) AS gross_profit,
        (SUM(gross_income) / NULLIF(SUM(total), 0))::numeric(12, 6) AS gross_margin,
        PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY rating)::numeric(4, 2) AS median_rating
    FROM silver.supermarket_sales_clean
    WHERE rating IS NULL OR rating BETWEEN 0 AND 10
    GROUP BY branch, product_line
),
quartiles AS (
    SELECT
        PERCENTILE_CONT(0.25) WITHIN GROUP (ORDER BY revenue) AS revenue_p25,
        PERCENTILE_CONT(0.75) WITHIN GROUP (ORDER BY revenue) AS revenue_p75,
        PERCENTILE_CONT(0.25) WITHIN GROUP (ORDER BY gross_profit) AS profit_p25,
        PERCENTILE_CONT(0.75) WITHIN GROUP (ORDER BY gross_profit) AS profit_p75,
        PERCENTILE_CONT(0.25) WITHIN GROUP (ORDER BY median_rating) AS rating_p25,
        PERCENTILE_CONT(0.75) WITHIN GROUP (ORDER BY median_rating) AS rating_p75
    FROM gold_base
),
banded AS (
    SELECT
        b.*,
        CASE
            WHEN b.revenue >= q.revenue_p75 THEN 'High'
            WHEN b.revenue < q.revenue_p25 THEN 'Low'
            ELSE 'Medium'
        END AS revenue_band,
        CASE
            WHEN b.gross_profit >= q.profit_p75 THEN 'High'
            WHEN b.gross_profit < q.profit_p25 THEN 'Low'
            ELSE 'Medium'
        END AS profit_band,
        CASE
            WHEN b.median_rating >= q.rating_p75 THEN 'High'
            WHEN b.median_rating < q.rating_p25 THEN 'Low'
            ELSE 'Medium'
        END AS rating_band
    FROM gold_base b
    CROSS JOIN quartiles q
),
segmented AS (
    SELECT
        *,
        CASE
            WHEN revenue_band = 'High'
             AND profit_band = 'High'
             AND rating_band IN ('High', 'Medium')
                THEN 'Star'
            WHEN revenue_band IN ('Low', 'Medium')
             AND profit_band = 'High'
             AND rating_band IN ('High', 'Medium')
                THEN 'Opportunity'
            WHEN revenue_band = 'Low'
             AND profit_band = 'Low'
             AND rating_band IN ('Low', 'Medium')
                THEN 'Problem'
            WHEN revenue_band = 'High'
             AND (profit_band IN ('Low', 'Medium') OR rating_band = 'Low')
                THEN 'Warning'
            ELSE 'Mixed'
        END AS segment
    FROM banded
)
INSERT INTO gold.supermarket_sales (
    branch,
    product_line,
    transaction_count,
    revenue,
    gross_profit,
    gross_margin,
    median_rating,
    revenue_band,
    profit_band,
    rating_band,
    segment,
    segment_meaning,
    published_at,
    dag_run_id
)
SELECT
    branch,
    product_line,
    transaction_count,
    revenue,
    gross_profit,
    gross_margin,
    median_rating,
    revenue_band,
    profit_band,
    rating_band,
    segment,
    CASE segment
        WHEN 'Star' THEN 'Dang hoat dong tot toan dien'
        WHEN 'Opportunity' THEN 'Hieu qua tot nhung chua khai thac het'
        WHEN 'Problem' THEN 'Hieu qua kinh doanh yeu'
        WHEN 'Warning' THEN 'Co quy mo nhung co van de ve loi nhuan hoac CX'
        ELSE 'Tin hieu pha tron, can drill-down'
    END AS segment_meaning,
    NOW() AS published_at,
    :dag_run_id AS dag_run_id
FROM segmented;
