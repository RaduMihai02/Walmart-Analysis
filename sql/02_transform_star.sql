-- Populate dimensions and facts from staging tables
USE walmart;

-- dim_store
INSERT INTO dim_store (store_id, store_type, store_size)
SELECT DISTINCT s.Store,
       s.Type,
       CAST(NULLIF(s.Size,'') AS UNSIGNED)
FROM stg_stores s
ON DUPLICATE KEY UPDATE store_type = VALUES(store_type), store_size = VALUES(store_size);

-- dim_dept
INSERT INTO dim_dept (dept_id)
SELECT DISTINCT t.Dept FROM stg_train t
ON DUPLICATE KEY UPDATE dept_id = VALUES(dept_id);

-- dim_date (from union of all dates in train and features)
INSERT INTO dim_date (week_date, year, week_of_year, year_week, is_holiday)
SELECT d.week_date,
       YEAR(d.week_date) AS year,
       WEEK(d.week_date, 3) AS week_of_year,  -- ISO-like week
       CONCAT(YEAR(d.week_date), '-', LPAD(WEEK(d.week_date, 3), 2, '0')) AS year_week,
       MAX(d.is_holiday) AS is_holiday
FROM (
  SELECT Date AS week_date,
         MAX(CASE WHEN UPPER(IsHoliday) IN ('TRUE','1') THEN 1 ELSE 0 END) AS is_holiday
  FROM stg_train GROUP BY Date
  UNION ALL
  SELECT Date AS week_date,
         MAX(CASE WHEN UPPER(IsHoliday) IN ('TRUE','1') THEN 1 ELSE 0 END) AS is_holiday
  FROM stg_features GROUP BY Date
) d
GROUP BY d.week_date
ON DUPLICATE KEY UPDATE year = VALUES(year), week_of_year = VALUES(week_of_year), year_week = VALUES(year_week), is_holiday = VALUES(is_holiday);

-- fact_weekly_sales
INSERT INTO fact_weekly_sales (store_id, dept_id, week_date, weekly_sales, is_holiday)
SELECT t.Store, t.Dept, t.Date, t.Weekly_Sales,
       CASE WHEN UPPER(t.IsHoliday) IN ('TRUE','1') THEN 1 ELSE 0 END
FROM stg_train t
ON DUPLICATE KEY UPDATE weekly_sales = VALUES(weekly_sales), is_holiday = VALUES(is_holiday);

-- f_store_features
INSERT INTO f_store_features (
  store_id, week_date, is_holiday, temperature, fuel_price, cpi, unemployment,
  markdown1, markdown2, markdown3, markdown4, markdown5, promo_flag
)
SELECT
  f.Store AS store_id,
  f.Date  AS week_date,
  MAX(CASE WHEN UPPER(f.IsHoliday) IN ('TRUE','1') THEN 1 ELSE 0 END) AS is_holiday,
  MAX(CASE WHEN TRIM(f.Temperature)  REGEXP '^-?[0-9]+(\\.[0-9]+)?$' THEN CAST(f.Temperature  AS DECIMAL(9,4))  END) AS temperature,
  MAX(CASE WHEN TRIM(f.Fuel_Price)   REGEXP '^-?[0-9]+(\\.[0-9]+)?$' THEN CAST(f.Fuel_Price   AS DECIMAL(9,4))  END) AS fuel_price,
  MAX(CASE WHEN TRIM(f.CPI)          REGEXP '^-?[0-9]+(\\.[0-9]+)?$' THEN CAST(f.CPI          AS DECIMAL(11,5)) END) AS cpi,
  MAX(CASE WHEN TRIM(f.Unemployment) REGEXP '^-?[0-9]+(\\.[0-9]+)?$' THEN CAST(f.Unemployment AS DECIMAL(9,4))  END) AS unemployment,
  MAX(CASE WHEN UPPER(NULLIF(f.MarkDown1,'')) NOT IN ('NA') AND TRIM(f.MarkDown1) REGEXP '^-?[0-9]+(\\.[0-9]+)?$' THEN CAST(f.MarkDown1 AS DECIMAL(12,2)) END) AS markdown1,
  MAX(CASE WHEN UPPER(NULLIF(f.MarkDown2,'')) NOT IN ('NA') AND TRIM(f.MarkDown2) REGEXP '^-?[0-9]+(\\.[0-9]+)?$' THEN CAST(f.MarkDown2 AS DECIMAL(12,2)) END) AS markdown2,
  MAX(CASE WHEN UPPER(NULLIF(f.MarkDown3,'')) NOT IN ('NA') AND TRIM(f.MarkDown3) REGEXP '^-?[0-9]+(\\.[0-9]+)?$' THEN CAST(f.MarkDown3 AS DECIMAL(12,2)) END) AS markdown3,
  MAX(CASE WHEN UPPER(NULLIF(f.MarkDown4,'')) NOT IN ('NA') AND TRIM(f.MarkDown4) REGEXP '^-?[0-9]+(\\.[0-9]+)?$' THEN CAST(f.MarkDown4 AS DECIMAL(12,2)) END) AS markdown4,
  MAX(CASE WHEN UPPER(NULLIF(f.MarkDown5,'')) NOT IN ('NA') AND TRIM(f.MarkDown5) REGEXP '^-?[0-9]+(\\.[0-9]+)?$' THEN CAST(f.MarkDown5 AS DECIMAL(12,2)) END) AS markdown5,
  CASE WHEN (
    COALESCE(MAX(CASE WHEN UPPER(NULLIF(f.MarkDown1,'')) NOT IN ('NA') AND TRIM(f.MarkDown1) REGEXP '^-?[0-9]+(\\.[0-9]+)?$' THEN CAST(f.MarkDown1 AS DECIMAL(12,2)) END),0) +
    COALESCE(MAX(CASE WHEN UPPER(NULLIF(f.MarkDown2,'')) NOT IN ('NA') AND TRIM(f.MarkDown2) REGEXP '^-?[0-9]+(\\.[0-9]+)?$' THEN CAST(f.MarkDown2 AS DECIMAL(12,2)) END),0) +
    COALESCE(MAX(CASE WHEN UPPER(NULLIF(f.MarkDown3,'')) NOT IN ('NA') AND TRIM(f.MarkDown3) REGEXP '^-?[0-9]+(\\.[0-9]+)?$' THEN CAST(f.MarkDown3 AS DECIMAL(12,2)) END),0) +
    COALESCE(MAX(CASE WHEN UPPER(NULLIF(f.MarkDown4,'')) NOT IN ('NA') AND TRIM(f.MarkDown4) REGEXP '^-?[0-9]+(\\.[0-9]+)?$' THEN CAST(f.MarkDown4 AS DECIMAL(12,2)) END),0) +
    COALESCE(MAX(CASE WHEN UPPER(NULLIF(f.MarkDown5,'')) NOT IN ('NA') AND TRIM(f.MarkDown5) REGEXP '^-?[0-9]+(\\.[0-9]+)?$' THEN CAST(f.MarkDown5 AS DECIMAL(12,2)) END),0)
  ) > 0 THEN 1 ELSE 0 END AS promo_flag
FROM stg_features f
GROUP BY f.Store, f.Date
ON DUPLICATE KEY UPDATE
  is_holiday = VALUES(is_holiday),
  temperature = VALUES(temperature),
  fuel_price = VALUES(fuel_price),
  cpi = VALUES(cpi),
  unemployment = VALUES(unemployment),
  markdown1 = VALUES(markdown1),
  markdown2 = VALUES(markdown2),
  markdown3 = VALUES(markdown3),
  markdown4 = VALUES(markdown4),
  markdown5 = VALUES(markdown5),
  promo_flag = VALUES(promo_flag);
