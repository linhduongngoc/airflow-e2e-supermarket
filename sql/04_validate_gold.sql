


WITH silver_metrics AS (
    SELECT
        COUNT(*)::numeric AS transaction_count,
        COALESCE(SUM(total), 0)::numeric(18, 4) AS revenue,
        COALESCE(SUM(gross_income), 0)::numeric(18, 4) AS gross_profit
    FROM silver.supermarket_sales_clean
),


gold_metrics AS (
    SELECT
        COALESCE(SUM(transaction_count), 0)::numeric AS transaction_count,
        COALESCE(SUM(revenue), 0)::numeric(18, 4) AS revenue,
        COALESCE(SUM(gross_profit), 0)::numeric(18, 4) AS gross_profit
    FROM gold.supermarket_sales
),


checks AS (
    SELECT
        'transaction_count' AS check_name,
        s.transaction_count AS silver_value,
        g.transaction_count AS gold_value
    FROM silver_metrics s
    CROSS JOIN gold_metrics g
    WHERE s.transaction_count <> g.transaction_count

    UNION ALL

    SELECT
        'revenue' AS check_name,
        s.revenue AS silver_value,
        g.revenue AS gold_value
    FROM silver_metrics s
    CROSS JOIN gold_metrics g
    WHERE s.revenue <> g.revenue

    UNION ALL

    SELECT
        'gross_profit' AS check_name,
        s.gross_profit AS silver_value,
        g.gross_profit AS gold_value
    FROM silver_metrics s
    CROSS JOIN gold_metrics g
    WHERE s.gross_profit <> g.gross_profit

    UNION ALL

    SELECT
        'missing_segment' AS check_name,
        COUNT(*)::numeric AS silver_value,
        0::numeric AS gold_value
    FROM gold.supermarket_sales
    WHERE segment IS NULL
    HAVING COUNT(*) > 0
)
SELECT *
FROM checks
ORDER BY check_name;
