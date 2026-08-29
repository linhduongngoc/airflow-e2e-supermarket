# Airflow E2E Supermarket Pipeline

Project này chạy pipeline E2E bằng Apache Airflow + Docker Compose cho dữ liệu `Supermarket_sales.xlsx`.

## Kiến trúc

- `postgres`: Postgres trong Docker, dùng 2 database:
  - `airflow`: metadata DB cho Airflow.
  - `supermarket`: data warehouse nhỏ cho pipeline, gồm schema `bronze`, `silver`, `gold`.
- `airflow-init`: chạy migration DB Airflow và tạo user admin.
- `airflow-webserver`: Airflow UI tại `http://localhost:8080`.
- `airflow-scheduler`: scheduler đọc DAG và chạy task.

Pipeline DAG: `supermarket_sales_bronze_silver_gold`

Luồng task:

1. `ingest_bronze`: đọc Excel sheet `supermarket_sales`, nạp raw vào `bronze.supermarket_sales_raw`.
2. `transform_silver`: chuẩn hóa datatype, bỏ duplicate theo `invoice_id`, validate business rules, publish `silver.supermarket_sales_clean`.
3. `build_gold`: tổng hợp theo grain `Branch x Product Line`, tính Revenue, Gross Profit, Gross Margin, Median Rating, band P25/P75 và segment.
4. `validate_gold`: reconcile Revenue, Gross Profit, Transaction Count giữa Silver và Gold.

## Cấu trúc thư mục

```text
airflow-e2e-supermarket/
  dags/
    supermarket_sales_bsg_dag.py
    scripts/
      common.py
      ingest_bronze.py
      transform_silver.py
      build_gold.py
      validate_gold.py
  data/
    raw/
      Supermarket_sales.xlsx
  sql/
    init-supermarket.sql
    02_transform_silver.sql
    03_build_gold.sql
    04_validate_gold.sql
  logs/
  plugins/
  Dockerfile
  docker-compose.yml
  requirements.txt
  README.md
```

## Chạy lần đầu

Mở PowerShell tại thư mục project:

```powershell
cd "D:\l001Course\DEMindX\DE_LV2_Data Processsing And Automation\Final Project - K2\airflow-e2e-supermarket"
```

Build image và khởi tạo Airflow metadata DB:

```powershell
docker compose up airflow-init
```

Chạy Airflow:

```powershell
docker compose up -d
```

Nếu đã chạy container trước khi có thay đổi trong `docker-compose.yml`, recreate service để nhận đủ volume/code mới:

```powershell
docker compose up -d --force-recreate airflow-webserver airflow-scheduler
```

Mở Airflow UI:

```text
http://localhost:8080
```

Tài khoản mặc định:

```text
username: airflow
password: airflow
```

## Trigger DAG

Trong Airflow UI:

1. Mở DAG `supermarket_sales_bronze_silver_gold`.
2. Bật DAG nếu đang paused.
3. Chọn `Trigger DAG`.
4. Theo dõi từng task trong Graph/Grid view.

## Verify dữ liệu

Kết nối Postgres từ máy host:

```text
host: localhost
port: 5433
user: airflow
password: airflow
database: supermarket
```

Query kiểm tra:

```sql
SELECT COUNT(*) FROM bronze.supermarket_sales_raw;
SELECT COUNT(*) FROM silver.supermarket_sales_clean;
SELECT COUNT(*) FROM gold.supermarket_sales;

SELECT
    SUM(total) AS silver_revenue,
    SUM(gross_income) AS silver_gross_profit,
    COUNT(*) AS silver_transaction_count
FROM silver.supermarket_sales_clean;

SELECT
    SUM(revenue) AS gold_revenue,
    SUM(gross_profit) AS gold_gross_profit,
    SUM(transaction_count) AS gold_transaction_count
FROM gold.supermarket_sales;

SELECT *
FROM gold.supermarket_sales
ORDER BY branch, product_line;
```

## Business Rules

- Bronze giữ raw business value, chỉ thêm metadata kỹ thuật.
- Silver:
  - `1 row = 1 Invoice/Transaction`.
  - Chuẩn hóa datatype.
  - Drop duplicate theo `invoice_id`, giữ bản đầu tiên.
  - Validate `quantity > 0`, `total >= 0`, `gross_income >= 0`, `rating` trong khoảng `0..10`.
- Gold:
  - Grain: `1 row = 1 Branch x Product Line`.
  - `revenue = SUM(total)`.
  - `gross_profit = SUM(gross_income)`.
  - `gross_margin = SUM(gross_income) / SUM(total)`.
  - `median_rating = MEDIAN(rating)`.
  - Band `High/Medium/Low` dùng P25/P75 của cùng population.

Segment:

- `Star`: Revenue High + Profit High + Rating High/Medium.
- `Opportunity`: Revenue Low/Medium + Profit High + Rating High/Medium.
- `Problem`: Revenue Low + Profit Low + Rating Low/Medium.
- `Warning`: Revenue High + Profit Low/Medium hoặc Rating Low.
- `Mixed`: các trường hợp còn lại.

## SQL xử lý dữ liệu

- `sql/init-supermarket.sql`: chỉ dùng để init database, schema và table khi Postgres volume được tạo lần đầu.
- `sql/02_transform_silver.sql`: xử lý Bronze sang Silver bằng SQL.
- `sql/03_build_gold.sql`: aggregate Silver sang Gold bằng SQL.
- `sql/04_validate_gold.sql`: reconcile Silver và Gold bằng SQL.

Các Python script trong `dags/scripts/` là wrapper cho Airflow: mở transaction, gọi SQL file, ghi log và rollback nếu task lỗi.

## Database nằm ở đâu?

Postgres chạy trong Docker service `postgres`.

- Data vật lý nằm trong Docker volume: `airflow-e2e-supermarket_postgres-db-volume`.
- Airflow metadata nằm trong database `airflow`.
- Dữ liệu pipeline nằm trong database `supermarket`, schemas `bronze`, `silver`, `gold`.

Lưu ý: file `sql/init-supermarket.sql` chỉ tự chạy khi Postgres volume được tạo lần đầu. Nếu đã từng chạy và muốn init lại từ đầu, cần xóa volume bằng lệnh Docker phù hợp sau khi đã chắc chắn không cần dữ liệu cũ.

## Debug lỗi thường gặp

Xem log service:

```powershell
docker compose logs -f airflow-webserver
docker compose logs -f airflow-scheduler
docker compose logs -f postgres
```

Xem log task trong Airflow UI:

```text
DAG -> task -> Logs
```

Các lỗi hay gặp:

- Port `8080` bị chiếm: đổi mapping `8080:8080` trong `docker-compose.yml`.
- Port `5433` bị chiếm: đổi mapping `5433:5432`.
- Không thấy database `supermarket`: Postgres volume có thể đã tạo trước khi có init SQL. Cần tạo DB/schema thủ công hoặc reset volume.
- DAG không hiện: kiểm tra `docker compose logs -f airflow-scheduler`, lỗi import DAG thường nằm ở scheduler log.
- Task lỗi không đọc được Excel: kiểm tra file `data/raw/Supermarket_sales.xlsx` có tồn tại trong project và container mount đúng vào `/opt/airflow/data/raw/Supermarket_sales.xlsx`.
- Validation fail: chạy query reconcile ở mục Verify để xem lệch ở Revenue, Gross Profit hay Transaction Count.

## Dừng project

```powershell
docker compose down
```

Nếu muốn dừng và xóa volume database:

```powershell
docker compose down -v
```

Chỉ dùng `-v` khi muốn reset toàn bộ database Docker của project.
