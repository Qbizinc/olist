-- models/gold/core/fct_payments.sql
-- One row per payment (order_id, payment_sequential). An order can be paid in several payments
-- and methods; vouchers are marketing-funded and Finance excludes them from revenue.
SELECT
    (payments.order_id || '-' || payments.payment_sequential)::VARCHAR AS payment_key,
    payments.order_id::VARCHAR AS order_id,
    payments.payment_sequential::NUMBER(38, 0) AS payment_sequential,
    payments.payment_type::VARCHAR AS payment_type,
    payments.payment_installments::NUMBER(38, 0) AS payment_installments,
    payments.payment_value::NUMBER(38, 2) AS payment_value,
    orders.customer_id::VARCHAR AS customer_id,
    orders.order_status::VARCHAR AS order_status,
    orders.order_purchase_timestamp::DATE AS order_purchase_date
FROM {{ ref('stg_olist_order_payments') }} AS payments
INNER JOIN {{ ref('stg_olist_orders') }} AS orders
    ON payments.order_id = orders.order_id
