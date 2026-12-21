-- models/gold/marts/monthly_sales_usd.sql
-- Monthly item sales by product category in BRL and USD, each item converted at the BRL->USD
-- rate of its purchase date.
SELECT
    DATE_TRUNC('MONTH', items.order_purchase_date)::DATE AS order_purchase_month,
    products.product_category AS product_category,
    COUNT(DISTINCT items.order_id) AS orders,
    COUNT(*) AS items,
    SUM(items.price) AS price_brl,
    SUM(items.freight_value) AS freight_brl,
    SUM(items.price * fx.usd_per_brl) AS price_usd,
    SUM(items.freight_value * fx.usd_per_brl) AS freight_usd,
    DIV0(SUM(items.price * fx.usd_per_brl), SUM(items.price)) AS avg_usd_per_brl
FROM {{ ref('gold_fct_order_items') }} AS items
LEFT JOIN {{ ref('gold_dim_product') }} AS products
    ON items.product_id = products.product_id
LEFT JOIN {{ ref('fct_fx_rate_daily') }} AS fx
    ON items.order_purchase_date = fx.rate_date
GROUP BY 1, 2
