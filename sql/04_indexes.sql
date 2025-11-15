USE walmart;

-- Additional indexes for analysis workloads
CREATE INDEX ix_fws_store_week ON fact_weekly_sales(store_id, week_date);
CREATE INDEX ix_fws_dept_week  ON fact_weekly_sales(dept_id, week_date);
CREATE INDEX ix_feat_store_week ON f_store_features(store_id, week_date);
CREATE INDEX ix_dim_date_year_week ON dim_date(year, week_of_year);
