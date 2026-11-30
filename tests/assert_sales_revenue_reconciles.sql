-- Sales revenue (mart, customer summary and SILVER items) equals item price summed from staging.
WITH totals AS (
    SELECT
        (SELECT SUM(price) FROM {{ ref('stg_olist_order_items') }}) AS staged,
        (SELECT SUM(revenue) FROM {{ ref('sales_monthly_performance') }}) AS sales_mart,
        (SELECT SUM("PRICE_SUM") FROM {{ ref('customer_summary') }}) AS customer_summary,
        (SELECT SUM(price) FROM {{ ref('fct_order_items') }}) AS silver_items
)
SELECT *
FROM totals
WHERE ABS(sales_mart - staged) > 0.01
    OR ABS(customer_summary - staged) > 0.01
    OR ABS(silver_items - staged) > 0.01
