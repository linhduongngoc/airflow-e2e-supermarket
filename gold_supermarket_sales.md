# gold.supermarket_sales

Snapshot generated from database `supermarket` on `localhost:5433`.

Query:

```sql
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
    segment_meaning,
    published_at,
    dag_run_id
FROM gold.supermarket_sales
ORDER BY branch, product_line;
```

Row count: `18`

Current pipeline row counts:

| layer | row_count |
|---|---:|
| bronze | 1000 |
| silver | 1000 |
| gold | 18 |

Result:

| branch | product_line | transaction_count | revenue | gross_profit | gross_margin | median_rating | revenue_band | profit_band | rating_band | segment | segment_meaning | published_at | dag_run_id |
|---|---|---:|---:|---:|---:|---:|---|---|---|---|---|---|---|
| A | Electronic accessories | 60 | 18317.1135 | 872.2435 | 0.047619 | 6.80 | Medium | Medium | Medium | Mixed | Tin hieu pha tron, can drill-down | 2026-08-29 13:25:16.866396+00 | manual__2026-08-29T13:25:10.605351+00:00 |
| A | Fashion accessories | 51 | 16332.5085 | 777.7385 | 0.047619 | 7.20 | Low | Low | Medium | Problem | Hieu qua kinh doanh yeu | 2026-08-29 13:25:16.866396+00 | manual__2026-08-29T13:25:10.605351+00:00 |
| A | Food and beverages | 58 | 17163.1005 | 817.2905 | 0.047619 | 7.45 | Medium | Medium | High | Mixed | Tin hieu pha tron, can drill-down | 2026-08-29 13:25:16.866396+00 | manual__2026-08-29T13:25:10.605351+00:00 |
| A | Health and beauty | 47 | 12597.7530 | 599.8930 | 0.047619 | 6.80 | Low | Low | Medium | Problem | Hieu qua kinh doanh yeu | 2026-08-29 13:25:16.866396+00 | manual__2026-08-29T13:25:10.605351+00:00 |
| A | Home and lifestyle | 65 | 22417.1955 | 1067.4855 | 0.047619 | 7.00 | High | High | Medium | Star | Dang hoat dong tot toan dien | 2026-08-29 13:25:16.866396+00 | manual__2026-08-29T13:25:10.605351+00:00 |
| A | Sports and travel | 59 | 19372.6995 | 922.5095 | 0.047619 | 7.40 | Medium | Medium | High | Mixed | Tin hieu pha tron, can drill-down | 2026-08-29 13:25:16.866396+00 | manual__2026-08-29T13:25:10.605351+00:00 |
| B | Electronic accessories | 55 | 17051.4435 | 811.9735 | 0.047619 | 7.00 | Medium | Medium | Medium | Mixed | Tin hieu pha tron, can drill-down | 2026-08-29 13:25:16.866396+00 | manual__2026-08-29T13:25:10.605351+00:00 |
| B | Fashion accessories | 62 | 16413.3165 | 781.5865 | 0.047619 | 6.70 | Medium | Medium | Medium | Mixed | Tin hieu pha tron, can drill-down | 2026-08-29 13:25:16.866396+00 | manual__2026-08-29T13:25:10.605351+00:00 |
| B | Food and beverages | 50 | 15214.8885 | 724.5185 | 0.047619 | 6.55 | Low | Low | Low | Problem | Hieu qua kinh doanh yeu | 2026-08-29 13:25:16.866396+00 | manual__2026-08-29T13:25:10.605351+00:00 |
| B | Health and beauty | 53 | 19980.6600 | 951.4600 | 0.047619 | 7.70 | High | High | High | Star | Dang hoat dong tot toan dien | 2026-08-29 13:25:16.866396+00 | manual__2026-08-29T13:25:10.605351+00:00 |
| B | Home and lifestyle | 50 | 17549.1645 | 835.6745 | 0.047619 | 6.45 | Medium | Medium | Low | Mixed | Tin hieu pha tron, can drill-down | 2026-08-29 13:25:16.866396+00 | manual__2026-08-29T13:25:10.605351+00:00 |
| B | Sports and travel | 62 | 19988.1990 | 951.8190 | 0.047619 | 6.35 | High | High | Low | Warning | Co quy mo nhung co van de ve loi nhuan hoac CX | 2026-08-29 13:25:16.866396+00 | manual__2026-08-29T13:25:10.605351+00:00 |
| C | Electronic accessories | 55 | 18968.9745 | 903.2845 | 0.047619 | 6.40 | Medium | Medium | Low | Mixed | Tin hieu pha tron, can drill-down | 2026-08-29 13:25:16.866396+00 | manual__2026-08-29T13:25:10.605351+00:00 |
| C | Fashion accessories | 65 | 21560.0700 | 1026.6700 | 0.047619 | 7.90 | High | High | High | Star | Dang hoat dong tot toan dien | 2026-08-29 13:25:16.866396+00 | manual__2026-08-29T13:25:10.605351+00:00 |
| C | Food and beverages | 66 | 23766.8550 | 1131.7550 | 0.047619 | 7.30 | High | High | High | Star | Dang hoat dong tot toan dien | 2026-08-29 13:25:16.866396+00 | manual__2026-08-29T13:25:10.605351+00:00 |
| C | Health and beauty | 52 | 16615.3260 | 791.2060 | 0.047619 | 7.20 | Medium | Medium | Medium | Mixed | Tin hieu pha tron, can drill-down | 2026-08-29 13:25:16.866396+00 | manual__2026-08-29T13:25:10.605351+00:00 |
| C | Home and lifestyle | 45 | 13895.5530 | 661.6930 | 0.047619 | 7.10 | Low | Low | Medium | Problem | Hieu qua kinh doanh yeu | 2026-08-29 13:25:16.866396+00 | manual__2026-08-29T13:25:10.605351+00:00 |
| C | Sports and travel | 45 | 15761.9280 | 750.5680 | 0.047619 | 6.70 | Low | Low | Medium | Problem | Hieu qua kinh doanh yeu | 2026-08-29 13:25:16.866396+00 | manual__2026-08-29T13:25:10.605351+00:00 |
