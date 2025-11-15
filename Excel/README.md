# Excel Retail Weekly Sales Dashboard

This document details the Excel dashboard built on top of a clean weekly dataset exported from a simple MySQL star schema. It covers the data, loading steps, KPIs, layout, refresh, QA, and troubleshooting.

Workbook: `walmart/Excel/Excel Walmart Analysis.xlsx`

## Overview

- Purpose: fast, trustworthy read on weekly sales with YoY and the incremental impact of promotions and holidays.
- Interactivity: Timeline (weeks), Department, Store Type, Promo (Yes/No), Holiday (Yes/No).
- Reliability: pivots all read from a single typed table loaded via Power Query; calculations are transparent and repeatable.

## What This Delivers (Business Value)

- Executive one‑pager with Total Sales, YoY growth, and incremental effects of promotions and holidays.
- Rapid diagnosis: filter by time window, department, and store type; toggle Promo/Holiday to isolate drivers.
- Sound methodology: uplift KPIs compare clean baselines (promo excludes holidays; holiday excludes promo) to avoid inflated insights.
- Repeatable craft: refresh picks up new data without rebuilding visuals; calculations live on a dedicated sheet.

## Data

- Source CSV: `walmart/data/raw/weekly_view_v3.csv` (exported from MySQL view `walmart.vw_weekly_store_dept`).
- Load method: Excel Power Query → From Text/CSV → set column names/types → map `promo_flag`/`is_holiday` to Yes/No text columns (`Promo`, `Holiday`) for slicers → Close & Load to table.

### How the data gets into Excel

1) Build the warehouse (see `walmart/sql/`):
   - `00_create_schema.sql` — creates dimensions, facts, features, and staging tables.
   - `01_load_examples.sql` — example `LOAD DATA LOCAL INFILE` for raw CSVs (`stores.csv`, `train.csv`, `features.csv`).
   - `02_transform_star.sql` — populates the star schema; derives `promo_flag`; enriches weekly date fields.
   - `03_summary_views.sql` — exposes `vw_weekly_store_dept` (primary export) and QA views.
   - `04_indexes.sql` — pragmatic indexing for speed.
2) Export `vw_weekly_store_dept` to `weekly_view_v3.csv` (Workbench result export or `SELECT ... INTO OUTFILE`).
3) Point Power Query to the CSV and load into Excel as a table.

## Data Dictionary (weekly_view_v3.csv)

- `store_id` (Number) — store identifier
- `dept_id` (Number) — department identifier
- `week_date` (Date) — week ending (dataset grain)
- `year` (Number) — calendar year of `week_date`
- `week_of_year` (Number) — WEEK(..., 3) ISO-like week number
- `year_week` (Text) — concatenated year-week, e.g., `2011-47`
- `store_type` (Text) — store format (A/B/C)
- `store_size` (Number) — store square footage
- `weekly_sales` (Decimal) — sales for store×dept in the week
- `promo_flag` (0/1) — 1 if markdowns present that week, else 0
- `is_holiday` (0/1) — 1 if holiday week, else 0
- `Promo` (Yes/No) — text mapping of `promo_flag` for slicers
- `Holiday` (Yes/No) — text mapping of `is_holiday` for slicers

## Dashboard Design (Sheets)

- `Overview` — interactive page with slicers and visuals.
- `Calculations` — helper averages/GETPIVOTDATA cells and small supporting pivots.
- Supporting pivot sheets (named) — one pivot per sheet to keep logic clean: `Promo_both`, `Holiday_both`, `Weekly_sales`, `Dept_weekly_sales`, `Sales`, `YoY%`, etc.

## KPIs and Definitions

- Total Sales — sum of `weekly_sales` under current filters.
- YoY % — Pivot “Show Values As → % Difference From → Base field: year → Base item: (previous)”; compares aligned weeks across years.
- Promo Uplift % — average sales on promo weeks vs non‑promo weeks, excluding holidays from both groups.
  - Promo Avg = avg(`weekly_sales`) where `promo_flag=1` and `is_holiday=0`.
  - No‑Promo Avg = avg(`weekly_sales`) where `promo_flag=0` and `is_holiday=0`.
  - Uplift % = (Promo Avg − No‑Promo Avg) ÷ No‑Promo Avg.
- Holiday Uplift % — symmetric logic with `is_holiday`, excluding promo from both groups.

### KPI cell implementation (GETPIVOTDATA)

- Use pivots to compute each KPI and surface values to `Overview` with `GETPIVOTDATA`.
- Example patterns (field names vary depending on your pivot):
  - Total Sales: `=GETPIVOTDATA("Sum of weekly_sales", Sales!$B$5)`
  - YoY %: `=GETPIVOTDATA("% Difference From", YoY%!$B$5)` where the value field is configured as “% Difference From → Base field: year → Base item: (previous)”.
  - Promo Uplift %: `=IFERROR((GETPIVOTDATA("Avg Sales", Promo_both!$B$5, "Promo", "Yes") - GETPIVOTDATA("Avg Sales", Promo_both!$B$5, "Promo", "No")) / GETPIVOTDATA("Avg Sales", Promo_both!$B$5, "Promo", "No"), 0)`
  - Holiday Uplift %: similar pattern using the `Holiday_both` pivot and `Holiday` slicer items.

Tip: Click a pivot value cell while editing a formula to auto‑insert a correct `GETPIVOTDATA` reference.

## Visuals and Filters (Overview)

- KPIs: Total Sales, YoY %, Promo Uplift %, Holiday Uplift %.
- Weekly trend line (by `week_date`), Top‑10 departments bar, Store Type split, YoY bar.
- Slicers: Timeline, Department, Store Type, Promo (Yes/No), Holiday (Yes/No).

### Pivot setup recipes (suggested)

- Weekly trend
  - Rows: `week_date` (sort ascending)
  - Values: Sum of `weekly_sales`
  - Format: line chart; connect Timeline slicer to this pivot

- Top‑10 departments
  - Rows: `dept_id` (or Department name if present)
  - Values: Sum of `weekly_sales`
  - Filter: Value Filters → Top 10 → Sum of `weekly_sales`
  - Sort: Descending by Sum of `weekly_sales`

- Store type split
  - Axis/Rows: `store_type`
  - Values: Sum of `weekly_sales`
  - Chart: clustered column

- YoY %
  - Rows: `year`
  - Values: Sum of `weekly_sales`
  - Show Values As: “% Difference From → Base field: year → Base item: (previous)”
  - Optionally set Rows to `week_of_year` for finer alignment

- Promo uplift pivot (`Promo_both`)
  - Filters: `is_holiday = 0`
  - Columns/Rows: `Promo` (Yes/No) or `promo_flag`
  - Values: Average of `weekly_sales` → rename to `Avg Sales`

- Holiday uplift pivot (`Holiday_both`)
  - Filters: `promo_flag = 0` (or `Promo = No`)
  - Columns/Rows: `Holiday` (Yes/No) or `is_holiday`
  - Values: Average of `weekly_sales` → rename to `Avg Sales`

## Build Steps (Repeatable)

1) Load `weekly_view_v3.csv` via Power Query as a table; set data types; add `Promo`/`Holiday` Yes/No mapping.
2) Insert pivots, one per sheet: `Weekly_sales`, `Dept_weekly_sales`, `Sales`, `YoY%`, `Promo_both`, `Holiday_both`.
3) Configure values/rows as in the recipes above; rename value fields (e.g., `Avg Sales`) consistently.
4) Use `GETPIVOTDATA` to surface KPI values to `Overview`.
5) Add slicers (Timeline, Promo, Holiday, Department, Store Type) and configure Report Connections:
   - Exclude the Promo slicer from `Holiday_both` and the Holiday slicer from `Promo_both`.
   - Keep pivot‑internal filters: `is_holiday=0` on `Promo_both`; `promo_flag=0` on `Holiday_both`.
6) Style the Overview; hide support sheets if desired.

## Refresh with a New CSV (Power Query)

1) Data → Queries & Connections → Edit → Source (gear) → select the latest CSV.
2) Confirm types and Yes/No mappings for `Promo`/`Holiday` still bind.
3) Close & Load; Data → Refresh All.
4) Reconnect slicers to new pivots if needed (Report Connections).
5) Check that KPI `GETPIVOTDATA` still references the intended pivot value fields; re‑click pivot value cells to regenerate references if field names changed.

## Quality and Validation

- Compare Excel outputs to QA views/CSVs (YoY, promo uplift, holiday uplift) if present under `walmart/data/raw/`.
- Validate YoY on aligned weeks and that uplift calculations exclude the other condition.
- Optionally compute department/store‑type breakouts in SQL to spot‑check Excel slicer results.

## Usage (for Stakeholders)

- Select a time window on the Timeline; refine by Promo/Holiday, Store Type, and Department.
- Read KPIs for outcomes and drivers; use weekly trend and Top‑10 to locate peaks and concentration.
- Export any view via Copy → Paste Special → Values for decks.

## Troubleshooting (quick)

- `#REF!` in KPI (GETPIVOTDATA): filters removed the referenced field/item or value name changed. Widen Timeline; wrap in `IFERROR(...,0)`; or re‑enter formula by clicking the pivot value cell.
- YoY % blank/unexpected: selection lacks matching prior‑year weeks. Expand Timeline (or set pivot rows to `week_of_year`).
- Uplifts change when toggling Promo/Holiday slicers: ensure these slicers are not connected to the opposite uplift pivot; keep pivots’ internal filters (`is_holiday=0` for Promo uplift; `promo_flag=0` for Holiday uplift).
- Missing 0/1 categories in slicers: Pivot → Field Settings → Layout & Print → check “Show items with no data”.
- Value field names changed after refresh: rename values consistently (e.g., `Avg Sales`) and re‑click value cells to regenerate `GETPIVOTDATA`.
- Timeline not filtering a pivot: Timeline → Report Connections → tick the affected pivot.

## Governance and Sharing

- Publish a protected viewer copy (lock workbook structure and Overview) while keeping objects interactive; keep an unprotected master for maintenance.
- Keep supporting sheets hidden for clarity; unhide for audit as needed.
- Protect steps (example): Review → Protect Workbook (structure), Review → Protect Sheet (Overview) with “Edit objects” allowed so slicers remain interactive.

## Assumptions and Limits

- Weekly grain; one row per store × department × week.
- `promo_flag` derived from markdowns > 0; not product‑level.
- YoY uses aligned weeks; handle week‑53 explicitly if present.
- Uplifts show association, not causation.


## Pointers

- SQL pipeline and export steps: `walmart/sql/README.md`.
- Requirements and versions: `walmart/REQUIREMENTS.md`.
- Insight memo: `walmart/INSIGHT_MEMO_WALMART_WEEKLY_SALES.md`.
