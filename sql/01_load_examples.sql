-- Example commands to load CSVs into staging tables using LOCAL INFILE
-- Note: Adjust the absolute file paths to your environment.
-- Ensure MySQL client/server allow LOCAL INFILE: start client with --local-infile=1

USE walmart;

-- Replace paths below (keep FIELDS and LINES as-is)
LOAD DATA LOCAL INFILE '/absolute/path/to/walmart/data/raw/stores.csv'
INTO TABLE stg_stores
FIELDS TERMINATED BY ',' ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(Store, Type, Size);

LOAD DATA LOCAL INFILE '/absolute/path/to/walmart/data/raw/train.csv'
INTO TABLE stg_train
FIELDS TERMINATED BY ',' ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(Store, Dept, @Date, Weekly_Sales, @IsHoliday)
SET Date = STR_TO_DATE(@Date, '%Y-%m-%d'),
    IsHoliday = @IsHoliday; -- keep raw TRUE/FALSE in staging

LOAD DATA LOCAL INFILE '/absolute/path/to/walmart/data/raw/features.csv'
INTO TABLE stg_features
FIELDS TERMINATED BY ',' ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 LINES
(Store, @Date, Temperature, Fuel_Price, MarkDown1, MarkDown2, MarkDown3, MarkDown4, MarkDown5, CPI, Unemployment, @IsHoliday)
SET Date = STR_TO_DATE(@Date, '%Y-%m-%d'),
    IsHoliday = @IsHoliday; -- keep raw TRUE/FALSE in staging
