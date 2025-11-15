# Insight Memo — Walmart Weekly Sales

## TL;DR
- Holiday uplift +5.3% and Promo uplift +1.5% versus clean baselines (non‑promo holiday; non‑holiday promo).
- Sales grew +6.9% in 2011 vs 2010, then declined −18.3% in 2012 vs 2011; Top‑10 departments drive 46.0% of all sales.
- Action: concentrate inventory, staffing, and promo execution on Top‑10 departments during holiday periods; validate and scale the promo patterns with positive lift.

## Business question
In one sentence: Where and when should we focus promotions and operations to maximize weekly sales performance?

## KPIs & definitions
- Total Sales = sum of `weekly_sales` over the selected period.
- YoY % = (Sales in current year − Sales in prior year) ÷ Sales in prior year over comparable weeks.
- Promo Uplift % = (Average sales on promo weeks − Average sales on non‑promo weeks) ÷ Average sales on non‑promo weeks, excluding holidays in both groups.
- Holiday Uplift % = (Average sales on holiday weeks − Average sales on non‑holiday weeks) ÷ Average sales on non‑holiday weeks, excluding promo weeks in both groups.

## Data & caveats
- Source: MySQL star schema and views (see `walmart/sql/`), exported as `weekly_view_v3.csv` and loaded to Excel via Power Query.
- Date range: 2010–2012, weekly grain at store×department.

## Method
- Tools: MySQL (views), Excel/Power Query (typed table, pivots), and a small Python aggregation for this memo.
- Steps: clean/load raw CSVs → populate star schema → build wide view `vw_weekly_store_dept` → export to CSV → load to Excel → compute KPIs (averages for uplifts; YoY via aligned weeks).

## Findings
- Holiday effect: +5.3% uplift on non‑promo weeks (Holiday Avg ≈ $16,657 vs Non‑Holiday Avg ≈ $15,817).  
  **So what:** plan inventory and staffing around holiday weeks; use uplift in forecasting and labor planning.
- Promo effect: +1.5% uplift on non‑holiday weeks (Promo Avg ≈ $16,055 vs Non‑Promo Avg ≈ $15,817).  
  **So what:** target promos to departments and store types that already over‑index to maximize ROI.
- Trend: +6.9% YoY in 2011 vs 2010; −18.3% YoY in 2012 vs 2011 (Totals: $2.289B → $2.448B → $2.000B).  
  **So what:** incorporate a lower baseline for 2012‑like conditions; investigate drivers (macro, store mix) before setting targets.
- Concentration: Top‑10 departments account for 46.0% of sales; Store Type A contributes 64.3% of total sales.  
  **So what:** focusing promos and availability on these departments and Store Type A yields the highest impact.
 

## Recommendation (owner, when, expected impact)
- Optimize holiday readiness for Top‑10 departments in Store Type A during peak weeks (next cycle). Expected effect: mid‑single‑digit sales lift in peak periods from improved availability and staffing.
- Validate promo uplift using the v3 dataset (two‑week analysis sprint). Expected effect: identify departments with positive ROI promos and scale those patterns.

## Risks / assumptions
- Weekly grain; uplift reflects association, not causation. Mitigate by adding controls (e.g., department fixed effects) in future analysis.
- Promo flag in v3 is derived from markdowns; ensure the derivation remains consistent across refreshes.
- Year‑to‑year comparability assumes aligned weeks; handle week 53 cases explicitly.

## Next steps
- Build the Power BI model mirroring the Excel Overview; add Drivers & Segments and Drillthrough pages.
- Parameterize Top‑N and add QA page comparing DAX measures to the SQL/CSV QA views.
- Consider simple forecasting (seasonal weekly baseline + holiday uplift) for operational planning.

**Appendix**
- Excel dashboard: `C:\\Users\\simaa\\OneDrive\\Desktop\\new proj cod\\walmart\\Excel` (Overview sheet in the workbook).
- SQL pipeline: `walmart/sql/README.md`.
- Data dictionary: see `walmart/Excel/README.md` → “Data Dictionary (weekly_view_v3.csv)”.

*Note on numbers*: Metrics in this memo align to the `weekly_view_v3.csv` export used by the Excel dashboard.
