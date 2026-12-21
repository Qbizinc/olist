-- models/gold/marts/sales_monthly_performance.sql
-- Sales / Commercial view, by PURCHASE month.
--   REVENUE             SUM(item price), every order status, freight excluded
--   ORDERS              orders placed with at least one item, every status
--   AVERAGE_ORDER_VALUE REVENUE / ORDERS
--   ON_TIME_RATE        seller SLA: shipped items handed to the carrier by shipping_limit_date
WITH orders AS (
    SELECT
        DATE_TRUNC('MONTH', order_purchase_date) AS reporting_month,
        COUNT_IF(item_count > 0) AS orders,
        SUM(items_price) AS revenue,
        SUM(item_count) AS items
    FROM {{ ref('fct_orders') }}
    GROUP BY 1
),

sla AS (
    SELECT
        DATE_TRUNC('MONTH', order_purchase_date) AS reporting_month,
        COUNT_IF(is_shipped_within_limit) AS items_shipped_within_limit,
        COUNT_IF(is_shipped_within_limit IS NOT NULL) AS items_shipped
    FROM {{ ref('gold_fct_order_items') }}
    GROUP BY 1
)

SELECT
    orders.reporting_month::DATE AS reporting_month,
    orders.revenue::NUMBER(38, 2) AS revenue,
    orders.orders::NUMBER(38, 0) AS orders,
    DIV0(orders.revenue, orders.orders)::NUMBER(38, 2) AS average_order_value,
    orders.items::NUMBER(38, 0) AS items,
    COALESCE(sla.items_shipped, 0)::NUMBER(38, 0) AS items_shipped,
    COALESCE(sla.items_shipped_within_limit, 0)::NUMBER(38, 0) AS items_shipped_within_limit,
    DIV0(sla.items_shipped_within_limit, sla.items_shipped)::NUMBER(5, 4) AS on_time_rate
FROM orders
LEFT JOIN sla
    ON orders.reporting_month = sla.reporting_month
