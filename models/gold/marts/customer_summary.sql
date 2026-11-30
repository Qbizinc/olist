-- models/gold/marts/customer_summary.sql
-- One row per person (customer_unique_id): lifetime item revenue, orders and first/last purchase.
-- Column names are kept from the original Omni export because Looker reads them.
SELECT
    customers.customer_unique_id AS "CUSTOMER_UNIQUE_ID",
    SUM(items.price) AS "PRICE_SUM",
    COUNT(DISTINCT items.order_id) AS "ORDER_ID_COUNT_DISTINCT",
    MIN(items.order_purchase_date) AS "ORDER_PURCHASE_TIMESTAMP_DATE__DATE_MIN",
    MAX(items.order_purchase_date) AS "ORDER_PURCHASE_TIMESTAMP_DATE__DATE_MAX",
    DIV0(SUM(items.price), COUNT(DISTINCT items.order_id)) AS "AVERAGE_ORDER_VALUE_1"
FROM {{ ref('gold_fct_order_items') }} AS items
INNER JOIN {{ ref('gold_dim_customer') }} AS customers
    ON items.customer_id = customers.customer_id
GROUP BY customers.customer_unique_id
