-- models/gold/marts/monthly_sales_by_product_category.sql
-- Item revenue and orders per purchase DAY and product category (the name says monthly; Looker and
-- Omni roll the day up). Column names are kept from the original Omni export.
SELECT
    items.order_purchase_date AS "ORDER_PURCHASE_TIMESTAMP_DATE_[DATE]",
    DATE_TRUNC('YEAR', items.order_purchase_date) AS "ORDER_PURCHASE_TIMESTAMP_DATE_[YEAR]",
    TO_CHAR(items.order_purchase_date, 'MMMM') AS "ORDER_PURCHASE_TIMESTAMP_DATE_[MONTH_NAME]",
    products.product_category AS "PRODUCT_CATEGORY_NAME_ENGLISH",
    SUM(items.price) AS "PRICE_SUM",
    COUNT(DISTINCT items.order_id) AS "ORDER_ID_COUNT_DISTINCT",
    MONTH(items.order_purchase_date) AS "ORDER_PURCHASE_TIMESTAMP_DATE_[MONTH_NAME]__OMNI_SORT"
FROM {{ ref('gold_fct_order_items') }} AS items
LEFT JOIN {{ ref('gold_dim_product') }} AS products
    ON items.product_id = products.product_id
GROUP BY 1, 2, 3, 4, 7
