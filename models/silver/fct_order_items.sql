-- models/silver/fct_order_items.sql
-- One row per order item (order_id, order_item_id). Payments are per order, so they are
-- summarised per order first: PAYMENT_TYPE is the order's first payment method, and
-- PAYMENT_VALUE is the order's total paid allocated by the item's share of price + freight.
-- Column names with [DATE] are kept for the Looker and Omni views that read this table.
WITH order_payments AS (
    SELECT
        order_id,
        SUM(payment_value) AS order_payment_value,
        MIN_BY(payment_type, payment_sequential) AS first_payment_type
    FROM {{ ref('stg_olist_order_payments') }}
    GROUP BY order_id
),

items AS (
    SELECT
        *,
        SUM(price + freight_value) OVER (PARTITION BY order_id) AS order_items_value
    FROM {{ ref('stg_olist_order_items') }}
)

SELECT
    items.order_id,
    items.order_item_id,
    items.product_id,
    items.seller_id,
    DATE_TRUNC('DAY', items.shipping_limit_date) AS "SHIPPING_LIMIT_DATE[DATE]",
    items.price,
    items.freight_value,
    orders.customer_id,
    DATE_TRUNC('DAY', orders.order_purchase_timestamp) AS "ORDER_PURCHASE_TIMESTAMP[DATE]",
    orders.order_status,
    products.product_category_name_english,
    payments.first_payment_type AS payment_type,
    payments.order_payment_value
        * DIV0(items.price + items.freight_value, items.order_items_value) AS payment_value
FROM items
INNER JOIN {{ ref('stg_olist_orders') }} AS orders
    ON items.order_id = orders.order_id
LEFT JOIN {{ ref('stg_olist_products') }} AS products
    ON items.product_id = products.product_id
LEFT JOIN order_payments AS payments
    ON items.order_id = payments.order_id
