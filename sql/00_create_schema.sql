-- Create schema and core tables for Walmart weekly sales analysis
DROP SCHEMA IF EXISTS walmart;
CREATE SCHEMA walmart;
USE walmart;

-- Dimension: Store
DROP TABLE IF EXISTS dim_store;
CREATE TABLE dim_store (
  store_id INT PRIMARY KEY,
  store_type VARCHAR(10),
  store_size INT
);

-- Dimension: Department (from data; simple numeric ID)
DROP TABLE IF EXISTS dim_dept;
CREATE TABLE dim_dept (
  dept_id INT PRIMARY KEY
);

-- Dimension: Date at weekly grain (use the dataset's Date as week_date)
DROP TABLE IF EXISTS dim_date;
CREATE TABLE dim_date (
  week_date DATE PRIMARY KEY,
  year INT,
  week_of_year INT,
  year_week VARCHAR(10),
  is_holiday TINYINT(1) DEFAULT 0
);

-- Fact: Weekly Sales (train.csv)
DROP TABLE IF EXISTS fact_weekly_sales;
CREATE TABLE fact_weekly_sales (
  store_id INT NOT NULL,
  dept_id INT NOT NULL,
  week_date DATE NOT NULL,
  weekly_sales DECIMAL(12,2) NOT NULL,
  is_holiday TINYINT(1) DEFAULT 0,
  PRIMARY KEY (store_id, dept_id, week_date),
  CONSTRAINT fk_fws_store FOREIGN KEY (store_id) REFERENCES dim_store(store_id),
  CONSTRAINT fk_fws_dept  FOREIGN KEY (dept_id) REFERENCES dim_dept(dept_id),
  CONSTRAINT fk_fws_date  FOREIGN KEY (week_date) REFERENCES dim_date(week_date)
);

-- Feature table per store/week (features.csv)
DROP TABLE IF EXISTS f_store_features;
CREATE TABLE f_store_features (
  store_id INT NOT NULL,
  week_date DATE NOT NULL,
  is_holiday TINYINT(1) DEFAULT 0,
  temperature DECIMAL(9,4),
  fuel_price DECIMAL(9,4),
  cpi DECIMAL(11,5),
  unemployment DECIMAL(9,4),
  markdown1 DECIMAL(12,2),
  markdown2 DECIMAL(12,2),
  markdown3 DECIMAL(12,2),
  markdown4 DECIMAL(12,2),
  markdown5 DECIMAL(12,2),
  promo_flag TINYINT(1),
  PRIMARY KEY (store_id, week_date),
  CONSTRAINT fk_feat_store FOREIGN KEY (store_id) REFERENCES dim_store(store_id),
  CONSTRAINT fk_feat_date  FOREIGN KEY (week_date) REFERENCES dim_date(week_date)
);

-- Staging tables (match CSVs exactly for easy LOAD DATA)
DROP TABLE IF EXISTS stg_stores;
CREATE TABLE stg_stores (
  Store INT,
  Type VARCHAR(10),
  Size INT
);

DROP TABLE IF EXISTS stg_train;
CREATE TABLE stg_train (
  Store INT,
  Dept INT,
  Date DATE,
  Weekly_Sales DECIMAL(12,2),
  IsHoliday VARCHAR(5)  -- values are TRUE/FALSE in CSV; keep as text in staging
);

DROP TABLE IF EXISTS stg_features;
CREATE TABLE stg_features (
  Store INT,
  Date DATE,
  Temperature DECIMAL(7,2),
  Fuel_Price DECIMAL(7,3),
  MarkDown1 DECIMAL(10,2),
  MarkDown2 DECIMAL(10,2),
  MarkDown3 DECIMAL(10,2),
  MarkDown4 DECIMAL(10,2),
  MarkDown5 DECIMAL(10,2),
  CPI DECIMAL(8,3),
  Unemployment DECIMAL(6,3),
  IsHoliday VARCHAR(5)  -- TRUE/FALSE in CSV; keep as text in staging
);

-- Helpful indexes (additionally to PKs)
CREATE INDEX ix_fws_week ON fact_weekly_sales(week_date);
CREATE INDEX ix_fws_dept ON fact_weekly_sales(dept_id);
CREATE INDEX ix_feat_week ON f_store_features(week_date);
