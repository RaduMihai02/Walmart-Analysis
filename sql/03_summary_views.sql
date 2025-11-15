-- Summary views to power Excel/Power BI
USE walmart;

-- Weekly by store & dept with features joined
DROP VIEW IF EXISTS vw_weekly_store_dept;
CREATE VIEW vw_weekly_store_dept AS
SELECT 
  s.store_id,
  s.dept_id,
  dd.week_date,
  dd.year,
  dd.week_of_year,
  dd.year_week,
  ds.store_type,
  ds.store_size,
  s.weekly_sales,
  COALESCE(sf.promo_flag, 0) AS promo_flag,
  sf.temperature,
  sf.fuel_price,
  sf.cpi,
  sf.unemployment,
  dd.is_holiday
FROM fact_weekly_sales s
JOIN dim_date dd       ON dd.week_date = s.week_date
JOIN dim_store ds      ON ds.store_id = s.store_id
JOIN dim_dept dpt      ON dpt.dept_id = s.dept_id
LEFT JOIN f_store_features sf ON sf.store_id = s.store_id AND sf.week_date = s.week_date;

-- YoY comparison at store+dept+week (align same week number)
DROP VIEW IF EXISTS vw_yoy_store_dept;
CREATE VIEW vw_yoy_store_dept AS
SELECT
  s_curr.store_id,
  s_curr.dept_id,
  dd_curr.week_of_year,
  dd_curr.year,
  s_curr.weekly_sales AS sales_curr,
  dd_prev.year        AS prev_year,
  s_prev.weekly_sales AS sales_prev,
  CASE WHEN s_prev.weekly_sales IS NULL OR s_prev.weekly_sales = 0 THEN NULL
       ELSE (s_curr.weekly_sales - s_prev.weekly_sales) / s_prev.weekly_sales END AS yoy_growth
FROM fact_weekly_sales AS s_curr
JOIN dim_date AS dd_curr
  ON dd_curr.week_date = s_curr.week_date
LEFT JOIN dim_date AS dd_prev
  ON dd_prev.week_of_year = dd_curr.week_of_year
 AND dd_prev.year        = dd_curr.year - 1
LEFT JOIN fact_weekly_sales AS s_prev
  ON s_prev.store_id = s_curr.store_id
 AND s_prev.dept_id  = s_curr.dept_id
 AND s_prev.week_date = dd_prev.week_date;

-- Promo vs baseline (store+dept): compare sales on promo weeks vs non‑promo weeks
DROP VIEW IF EXISTS vw_promo_vs_baseline;
CREATE VIEW vw_promo_vs_baseline AS
SELECT 
  s.store_id,
  s.dept_id,
  AVG(CASE WHEN COALESCE(sf.promo_flag,0)=1 THEN s.weekly_sales END) AS sales_promo,
  AVG(CASE WHEN COALESCE(sf.promo_flag,0)=0 THEN s.weekly_sales END) AS sales_no_promo,
  CASE WHEN AVG(CASE WHEN COALESCE(sf.promo_flag,0)=0 THEN s.weekly_sales END) IS NULL OR
            AVG(CASE WHEN COALESCE(sf.promo_flag,0)=0 THEN s.weekly_sales END)=0
       THEN NULL
       ELSE (
         AVG(CASE WHEN COALESCE(sf.promo_flag,0)=1 THEN s.weekly_sales END) -
         AVG(CASE WHEN COALESCE(sf.promo_flag,0)=0 THEN s.weekly_sales END)
       ) / AVG(CASE WHEN COALESCE(sf.promo_flag,0)=0 THEN s.weekly_sales END)
  END AS promo_uplift
FROM fact_weekly_sales s
LEFT JOIN f_store_features sf
  ON sf.store_id = s.store_id AND sf.week_date = s.week_date
GROUP BY s.store_id, s.dept_id;

-- Holiday effect (store+dept): holiday vs non‑holiday
DROP VIEW IF EXISTS vw_holiday_vs_baseline;
CREATE VIEW vw_holiday_vs_baseline AS
SELECT 
  s.store_id,
  s.dept_id,
  AVG(CASE WHEN dd.is_holiday=1 THEN s.weekly_sales END) AS sales_holiday,
  AVG(CASE WHEN dd.is_holiday=0 THEN s.weekly_sales END) AS sales_nonholiday,
  CASE WHEN AVG(CASE WHEN dd.is_holiday=0 THEN s.weekly_sales END) IS NULL OR
            AVG(CASE WHEN dd.is_holiday=0 THEN s.weekly_sales END)=0
       THEN NULL
       ELSE (
         AVG(CASE WHEN dd.is_holiday=1 THEN s.weekly_sales END) -
         AVG(CASE WHEN dd.is_holiday=0 THEN s.weekly_sales END)
       ) / AVG(CASE WHEN dd.is_holiday=0 THEN s.weekly_sales END)
  END AS holiday_uplift
FROM fact_weekly_sales s
JOIN dim_date dd ON dd.week_date = s.week_date
GROUP BY s.store_id, s.dept_id;
