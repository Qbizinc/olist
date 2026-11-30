-- Allocated PAYMENT_VALUE in SILVER.FCT_ORDER_ITEMS adds back up to the payments of orders with items.
WITH staged AS (
    SELECT SUM(payment_value) AS paid
    FROM {{ ref('stg_olist_order_payments') }}
    WHERE order_id IN (SELECT order_id FROM {{ ref('stg_olist_order_items') }})
),

allocated AS (
    SELECT SUM(payment_value) AS paid FROM {{ ref('fct_order_items') }}
)

SELECT staged.paid AS staged_paid, allocated.paid AS allocated_paid
FROM staged CROSS JOIN allocated
WHERE ABS(staged.paid - allocated.paid) > 1
