-- models/gold/core/dim_date.sql
-- One row per calendar day, 2016-01-01 to 2019-12-31 (Olist orders run Sep 2016 - Oct 2018).
-- Also the MetricFlow time spine.
WITH days AS (
    SELECT DATEADD('day', ROW_NUMBER() OVER (ORDER BY SEQ4()) - 1, '2016-01-01'::DATE) AS date_day
    FROM TABLE(GENERATOR(ROWCOUNT => 1461))
)

SELECT
    date_day::DATE AS date_day,
    DATE_TRUNC('MONTH', date_day)::DATE AS month_start,
    DATE_TRUNC('QUARTER', date_day)::DATE AS quarter_start,
    YEAR(date_day)::NUMBER(4, 0) AS year_number,
    MONTH(date_day)::NUMBER(2, 0) AS month_number,
    MONTHNAME(date_day)::VARCHAR AS month_name,
    DAYOFWEEKISO(date_day)::NUMBER(1, 0) AS day_of_week_iso,
    (DAYOFWEEKISO(date_day) IN (6, 7))::BOOLEAN AS is_weekend
FROM days
