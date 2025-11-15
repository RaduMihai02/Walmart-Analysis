# Walmart Weekly Sales — Project Overview

This repository provides a retail analytics solution with an Excel dashboard and a PowerBI presentation powered by a small MySQL star schema. Use the links below to dive into each part.

## Components

- Excel Dashboard: detailed guide and data dictionary → `walmart/Excel/README.md`
- Workbook file: `walmart/Excel/Excel Walmart Analysis.xlsx`
- SQL Modeling and export steps → `walmart/sql/README.md`
- Requirements (tools, versions, paths) → `walmart/REQUIREMENTS.md`
- Insight memo (findings and recommendations) → `walmart/INSIGHT_MEMO_WALMART_WEEKLY_SALES.md`

## Data

- Primary CSV for BI: `walmart/data/raw/weekly_view_v3.csv` (export of `walmart.vw_weekly_store_dept`).
- For Excel‑specific loading, KPIs, visuals, and troubleshooting, see `walmart/Excel/README.md`.

## Quick Start

- Build and export the dataset using the SQL scripts (`walmart/sql/README.md`).
- Open the Excel workbook and refresh via Power Query to the latest `weekly_view_v3.csv`.


