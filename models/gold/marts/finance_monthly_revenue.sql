-- models/gold/marts/finance_monthly_revenue.sql
-- Finance view, by DELIVERED month (revenue is recognised when the order is delivered).
--   REVENUE             payments collected on delivered orders, freight included, vouchers excluded
--   ORDERS              delivered orders
--   AVERAGE_ORDER_VALUE REVENUE / ORDERS
--   FREIGHT             freight on delivered orders
SELECT
    DATE_TRUNC('MONTH', order_delivered_date)::DATE AS reporting_month,
    SUM(non_voucher_payment_value)::NUMBER(38, 2) AS revenue,
    COUNT(*)::NUMBER(38, 0) AS orders,
    DIV0(SUM(non_voucher_payment_value), COUNT(*))::NUMBER(38, 2) AS average_order_value,
    SUM(items_freight)::NUMBER(38, 2) AS freight,
    SUM(voucher_value)::NUMBER(38, 2) AS voucher_value,
    SUM(payment_value)::NUMBER(38, 2) AS gross_payments
FROM {{ ref('fct_orders') }}
WHERE is_delivered
GROUP BY 1
