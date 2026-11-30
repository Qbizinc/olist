-- models/gold/core/fct_orders.sql
-- One row per order: lifecycle dates, item and payment totals, delivery outcome and review.
-- Area metrics (Sales, Finance, Logistics) are all built from this table and fct_order_items.
WITH items AS (
    SELECT
        order_id,
        COUNT(*) AS item_count,
        COUNT(DISTINCT seller_id) AS seller_count,
        SUM(price) AS items_price,
        SUM(freight_value) AS items_freight
    FROM {{ ref('stg_olist_order_items') }}
    GROUP BY order_id
),

payments AS (
    SELECT
        order_id,
        COUNT(*) AS payment_count,
        SUM(payment_value) AS payment_value,
        SUM(IFF(payment_type = 'voucher', payment_value, 0)) AS voucher_value
    FROM {{ ref('stg_olist_order_payments') }}
    GROUP BY order_id
),

reviews AS (
    SELECT
        order_id,
        AVG(review_score) AS review_score
    FROM {{ ref('stg_olist_order_reviews') }}
    GROUP BY order_id
)

SELECT
    orders.order_id::VARCHAR AS order_id,
    orders.customer_id::VARCHAR AS customer_id,
    orders.order_status::VARCHAR AS order_status,
    orders.order_purchase_timestamp::TIMESTAMP_NTZ AS order_purchase_at,
    orders.order_approved_at::TIMESTAMP_NTZ AS order_approved_at,
    orders.order_delivered_carrier_date::TIMESTAMP_NTZ AS order_carrier_at,
    orders.order_delivered_customer_date::TIMESTAMP_NTZ AS order_delivered_at,
    orders.order_estimated_delivery_date::TIMESTAMP_NTZ AS order_estimated_delivery_at,
    orders.order_purchase_timestamp::DATE AS order_purchase_date,
    orders.order_delivered_carrier_date::DATE AS order_carrier_date,
    orders.order_delivered_customer_date::DATE AS order_delivered_date,
    COALESCE(items.item_count, 0)::NUMBER(38, 0) AS item_count,
    COALESCE(items.seller_count, 0)::NUMBER(38, 0) AS seller_count,
    COALESCE(items.items_price, 0)::NUMBER(38, 2) AS items_price,
    COALESCE(items.items_freight, 0)::NUMBER(38, 2) AS items_freight,
    COALESCE(payments.payment_count, 0)::NUMBER(38, 0) AS payment_count,
    COALESCE(payments.payment_value, 0)::NUMBER(38, 2) AS payment_value,
    COALESCE(payments.voucher_value, 0)::NUMBER(38, 2) AS voucher_value,
    (COALESCE(payments.payment_value, 0) - COALESCE(payments.voucher_value, 0))::NUMBER(38, 2)
        AS non_voucher_payment_value,
    (orders.order_delivered_carrier_date IS NOT NULL)::BOOLEAN AS is_shipped,
    (orders.order_status = 'delivered' AND orders.order_delivered_customer_date IS NOT NULL)::BOOLEAN
        AS is_delivered,
    IFF(
        orders.order_delivered_customer_date IS NULL,
        NULL,
        orders.order_delivered_customer_date::DATE <= orders.order_estimated_delivery_date::DATE
    )::BOOLEAN AS is_delivered_on_time,
    DATEDIFF('day', orders.order_purchase_timestamp, orders.order_delivered_customer_date)::NUMBER(38, 0)
        AS delivery_days,
    reviews.review_score::NUMBER(3, 2) AS review_score
FROM {{ ref('stg_olist_orders') }} AS orders
LEFT JOIN items
    ON orders.order_id = items.order_id
LEFT JOIN payments
    ON orders.order_id = payments.order_id
LEFT JOIN reviews
    ON orders.order_id = reviews.order_id
