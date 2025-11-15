# Power BI Report — Walmart Weekly Sales

Quick Links
-----------
- PBIX: `PowerBI/Walmart PowerBI.pbix`
- PDF snapshot: `PowerBI/Walmart PowerBI PDF.pdf`

What This Report Shows
----------------------
- Weekly retail performance with the core KPIs: Total Sales, YoY %, Promo Uplift %, Holiday Uplift %.
- Immediate drivers and concentration: weekly trend line, Top‑10 departments, and store‑type mix.
- Drillthrough to store×department weekly detail for quick QA and “show your work” moments.

Pages
-----
- **Overview** — KPI cards (Total Sales, YoY %, Promo Uplift %, Holiday Uplift %); slicers for `week_date` (Between), `dept_id`, `store_type`, `Promo`, `Holiday`; visuals: weekly sales trend (line), Top‑10 departments by sales (bar), sales by store_type (clustered column), YoY bar if enabled.
- **Detail & Drillthrough** — Table with `store_id`, `dept_id`, `week_date`, `weekly_sales`, `Promo`, `Holiday`; Top‑15 stores by sales chart; right‑click drillthrough targets on `store_id` and `dept_id`.

Data Model (Import)
-------------------
- **weekly_view_v3** (fact for visuals): `store_id`, `dept_id`, `week_date`, `year`, `week_of_year`, `year_week`, `store_type`, `store_size`, `weekly_sales`, `promo_flag`, `is_holiday`, `Promo`, `Holiday`.
- **holiday_view_v1** (QA export) optional: `store_id`, `dept_id`, `sales_holiday`, `sales_nonholiday`, `holiday_uplift`.
- **yoy_view_v1** (QA export) optional: `store_id`, `dept_id`, `week_of_year`, `year`, `sales_curr`, `prev_year`, `sales_prev`, `yoy_growth`.
- **promo_view_v1** kept only as a reference (uplift column is null in source).
- Import mode with data embedded so it opens without configuring a gateway.

Key Measures (DAX)
------------------
- `Total Sales = SUM(weekly_view_v3[weekly_sales])`
- `YoY % = DIVIDE([Total Sales] - CALCULATE([Total Sales], DATEADD(weekly_view_v3[week_date], -1, YEAR)), CALCULATE([Total Sales], DATEADD(weekly_view_v3[week_date], -1, YEAR)))`
- `Promo Uplift % = DIVIDE(CALCULATE(AVERAGE(weekly_view_v3[weekly_sales]), weekly_view_v3[promo_flag] = 1, weekly_view_v3[is_holiday] = 0, ALL(weekly_view_v3[Promo])) - CALCULATE(AVERAGE(weekly_view_v3[weekly_sales]), weekly_view_v3[promo_flag] = 0, weekly_view_v3[is_holiday] = 0, ALL(weekly_view_v3[Promo])), CALCULATE(AVERAGE(weekly_view_v3[weekly_sales]), weekly_view_v3[promo_flag] = 0, weekly_view_v3[is_holiday] = 0, ALL(weekly_view_v3[Promo])))`
- `Holiday Uplift % = DIVIDE(CALCULATE(AVERAGE(weekly_view_v3[weekly_sales]), weekly_view_v3[is_holiday] = 1, weekly_view_v3[promo_flag] = 0, ALL(weekly_view_v3[Holiday])) - CALCULATE(AVERAGE(weekly_view_v3[weekly_sales]), weekly_view_v3[is_holiday] = 0, weekly_view_v3[promo_flag] = 0, ALL(weekly_view_v3[Holiday])), CALCULATE(AVERAGE(weekly_view_v3[weekly_sales]), weekly_view_v3[is_holiday] = 0, weekly_view_v3[promo_flag] = 0, ALL(weekly_view_v3[Holiday])))`
- Optional QA alignment measures (if you use the QA CSVs) mirror SQL outputs to spot‑check YoY and holiday uplift.

Visual Notes (Overview)
-----------------------
- Weekly trend: line chart by `week_date` (sum weekly_sales), timeline slicer connected.
- Top‑10 departments: bar chart with value filter Top 10 by sales; sorted descending.
- Store type split: clustered column by `store_type` with sum of `weekly_sales`.
- KPI cards: formatted with percentages and thousands separators; Promo/Holiday uplift cards ignore their own slicers for clean baselines.
- Slicer wiring: Promo slicer is not connected to Holiday uplift visuals; Holiday slicer not connected to Promo uplift visuals—prevents cross‑contamination of baselines.

How to Run
----------
1) Open `Walmart PowerBI.pbix` in Power BI Desktop (current version).
2) Use the Overview page for KPIs and high‑level visuals; drillthrough on store/department from charts to the Detail page.
3) Export as PDF/PNG for sharing (File → Export).

Refresh / Point to New Data
---------------------------
- Home → Transform data → Data source settings → Change Source → point to the latest `data/raw/weekly_view_v3.csv` (and QA CSVs if you use them).  
- Refresh; verify values still bind (Promo/Holiday slicers retain Yes/No mappings, value field names unchanged).
- If field names change, re‑select the value field in visuals or re‑enter the DAX reference.

Design Decisions
----------------------------------------------
- Import model for zero setup friction; embedded data opens instantly.
- One wide fact table to keep relationships simple; slicers work off the central weekly table.
- Measures (not calculated columns) for all KPIs; uplift formulas exclude the opposite condition to avoid inflated baselines.
- Clean, minimal visuals and consistent formatting to keep attention on the KPIs and trends.
