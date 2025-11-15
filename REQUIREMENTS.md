# Tools, Versions, and Data Sources

This project ships an Excel dashboard and a Power BI plan backed by a small MySQL star schema. Use the versions and paths below to reproduce or refresh.

## Tools & Versions

- Excel: Microsoft Excel 2016 (built and verified on Excel 2016). Any Microsoft 365/2019+ also works.
- Power BI Desktop: Current desktop app (builds from 2023+ recommended).
- MySQL:
  - MySQL Server 8.0 (tested)
  - MySQL Workbench 8.0 Community Edition (used for SQL authoring/export)
- Optional: Git (for this repo) and a text editor.

## Data Sources

- Database (MySQL)
  - Schema: `walmart`
  - Core tables: `dim_store`, `dim_dept`, `dim_date`, `fact_weekly_sales`, `f_store_features`
  - Staging: `stg_stores`, `stg_train`, `stg_features`
  - Views (for BI): `vw_weekly_store_dept` (primary), plus QA views `vw_yoy_store_dept`, `vw_promo_vs_baseline`, `vw_holiday_vs_baseline`
  - Scripts: `walmart/sql/00_create_schema.sql` → `04_indexes.sql` (see `walmart/sql/README.md`)

- Files (CSV)
  - Weekly export (primary): `walmart/data/raw/weekly_view_v3.csv`
  - Optional QA CSVs (if present): `walmart/data/raw/*_view_*.csv` (YoY, promo, holiday)

- Excel workbook location
  - `C:\\Users\\simaa\\OneDrive\\Desktop\\new proj cod\\walmart\\Excel` (the dashboard workbook with Overview and pivot sheets)

## Refresh Steps

- Excel (Power Query)
  1. Data → Queries & Connections → Edit → Source (gear) → point to the latest `weekly_view_v3.csv`.
  2. Verify column types and the Yes/No mappings for `Promo`/`Holiday`.
  3. Close & Load → Data → Refresh All. Confirm slicer connections and KPI formulas still bind.

- Power BI
  1. Home → Transform data → Data source settings → Change Source to the latest `weekly_view_v3.csv`.
  2. Refresh. Check model relationships and that DAX measures compute without errors.

- MySQL (to regenerate the CSV)
  1. Run scripts in order: `00_create_schema.sql` → `01_load_examples.sql` → `02_transform_star.sql` → `03_summary_views.sql` (optionally `04_indexes.sql`).
  2. Export `SELECT * FROM walmart.vw_weekly_store_dept` to `weekly_view_v3.csv` (Workbench export or `INTO OUTFILE` if permitted).

## Notes

- Enable `LOCAL INFILE` in MySQL client/server when loading raw CSVs into staging (see comments in `01_load_examples.sql`).
- The dashboard assumes weekly grain; YoY compares aligned weeks. Week 53 should be handled explicitly if present.
