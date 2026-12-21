-- models/gold/marts/logistics_monthly_delivery.sql
-- Logistics / Operations view, by CARRIER month (when the order was handed to the carrier).
--   ORDERS              orders handed to the carrier
--   ON_TIME_RATE        customer promise: delivered on or before the estimated delivery date,
--                       over the orders that reached the customer
--   FREIGHT             freight on shipped orders
--   FREIGHT_RATIO       FREIGHT / item price of the same orders
SELECT
    DATE_TRUNC('MONTH', order_carrier_date)::DATE AS reporting_month,
    COUNT(*)::NUMBER(38, 0) AS orders,
    COUNT_IF(order_delivered_at IS NOT NULL)::NUMBER(38, 0) AS delivered_orders,
    COUNT_IF(is_delivered_on_time)::NUMBER(38, 0) AS on_time_orders,
    DIV0(COUNT_IF(is_delivered_on_time), COUNT_IF(order_delivered_at IS NOT NULL))::NUMBER(5, 4)
        AS on_time_rate,
    AVG(delivery_days)::NUMBER(38, 2) AS average_delivery_days,
    COALESCE(SUM(delivery_days), 0)::NUMBER(38, 0) AS total_delivery_days,
    SUM(items_freight)::NUMBER(38, 2) AS freight,
    SUM(items_price)::NUMBER(38, 2) AS items_price,
    DIV0(SUM(items_freight), SUM(items_price))::NUMBER(5, 4) AS freight_ratio
FROM {{ ref('fct_orders') }}
WHERE is_shipped
GROUP BY 1
