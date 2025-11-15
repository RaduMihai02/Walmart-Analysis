# SQL Modeling for Retail Weekly Sales

This folder contains the SQL used to turn the raw Walmart Kaggle‑style CSVs into a tidy, analysis‑ready dataset for Excel/Power BI. The model is intentionally simple and auditable: a small star schema at weekly grain, plus views that surface the exact KPIs used in the dashboard.

## Files and Purpose

- `00_create_schema.sql`
  - Creates schema `walmart` and the core tables:
    - Dimensions: `dim_store(store_id, store_type, store_size)`, `dim_dept(dept_id)`, `dim_date(week_date, year, week_of_year, year_week, is_holiday)`.
    - Facts: `fact_weekly_sales(store_id, dept_id, week_date, weekly_sales, is_holiday)` at store×dept×week.
    - Features: `f_store_features(store_id, week_date, …, promo_flag)` aggregated from the raw `features.csv` (markdowns, CPI, unemployment, etc.).
  - Staging tables mirror the CSV headers for lossless `LOAD DATA` ingestion.

- `01_load_examples.sql`
  - Shows how to load `stores.csv`, `train.csv`, and `features.csv` into staging via `LOAD DATA LOCAL INFILE`.
  - Adjust absolute paths locally; client and server must allow `LOCAL INFILE`.

- `02_transform_star.sql`
  - Populates dimensions from staging with deduplication.
  - Builds `dim_date` from the union of dates in train/features and derives:
    - `year`, `week_of_year = WEEK(date, 3)` (mode 3 approximates ISO weeks), `year_week` string, and a week‑level `is_holiday`.
  - Loads `fact_weekly_sales` from `stg_train` and stores a row per store×dept×week.
  - Loads `f_store_features` per store×week with careful numeric casting and `promo_flag` logic:
    - `promo_flag = 1` if any MarkDown1–MarkDown5 > 0 on that store×week; otherwise `0`.

- `03_summary_views.sql`
  - `vw_weekly_store_dept`: joins weekly sales with store attributes, date attributes, and features; this is the single wide table exported to Excel (`weekly_view_v3.csv`).
  - `vw_yoy_store_dept`: aligns store×dept sales by `week_of_year` across years and computes YoY growth (used for QA).
  - `vw_promo_vs_baseline`: average sales on promo vs non‑promo weeks per store×dept and the resulting uplift (used for QA and benchmarking Excel logic).
  - `vw_holiday_vs_baseline`: average sales on holiday vs non‑holiday weeks per store×dept and the resulting uplift (QA baseline).

- `04_indexes.sql`
  - Adds pragmatic indexes for `fact_weekly_sales`, `f_store_features`, and `dim_date` to speed up the views.

## Running the Pipeline (typical flow)

1) Run `00_create_schema.sql` to create schema, dimensions, facts, and staging.
2) Run `01_load_examples.sql` after editing file paths to load CSVs into staging.
3) Run `02_transform_star.sql` to populate dimensions and facts and derive features/promo flags.
4) Run `03_summary_views.sql` to create the analysis views.
5) (Optional) Run `04_indexes.sql` if you expect repeated ad‑hoc querying.

## Exporting for Excel/Power BI

- Export the wide view to CSV:
  - MySQL Workbench: run `SELECT * FROM walmart.vw_weekly_store_dept` and use the “Export Resultset” button.
  - CLI example (requires server write permission):
    ```sql
    SELECT *
    FROM walmart.vw_weekly_store_dept
    INTO OUTFILE '/tmp/weekly_view_v3.csv'
    FIELDS TERMINATED BY ',' ENCLOSED BY '"'
    LINES TERMINATED BY '\n';
    ```
  - Save the file where Excel/Power Query can reach it and load as a table.

## Notes on Design Choices

- Weekly grain matches the original data; holiday and promo are week‑level signals.
- YoY alignment uses `week_of_year` to compare like‑for‑like weeks.
- Uplifts in the QA views are average‑based to avoid bias from unequal week counts.
- Numeric cleaning guards against `NA` strings and missing values when casting from staging.

## QA Artifacts

- The repo can include example CSVs under `walmart/data/raw/` for spot checks (e.g., weekly export and QA views for YoY, promo uplift, holiday uplift). These help verify that Excel/Power BI measures are consistent with SQL logic.
