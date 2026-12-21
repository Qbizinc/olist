-- Finance revenue equals non-voucher payments of delivered orders, computed from staging.
WITH staged AS (
    SELECT SUM(payments.payment_value) AS revenue
    FROM {{ ref('stg_olist_order_payments') }} AS payments
    INNER JOIN {{ ref('stg_olist_orders') }} AS orders
        ON payments.order_id = orders.order_id
    WHERE orders.order_status = 'delivered'
        AND orders.order_delivered_customer_date IS NOT NULL
        AND payments.payment_type <> 'voucher'
),

mart AS (
    SELECT SUM(revenue) AS revenue FROM {{ ref('finance_monthly_revenue') }}
)

SELECT staged.revenue AS staged_revenue, mart.revenue AS mart_revenue
FROM staged CROSS JOIN mart
WHERE ABS(staged.revenue - mart.revenue) > 0.01
