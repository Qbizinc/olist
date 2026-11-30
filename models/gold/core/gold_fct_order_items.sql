{{ config(alias='fct_order_items') }}
-- models/gold/core/gold_fct_order_items.sql (table GOLD.FCT_ORDER_ITEMS)
-- One row per order item. Same grain as SILVER.FCT_ORDER_ITEMS, with keys to every GOLD dim and
-- the seller's dispatch SLA (handed to the carrier by the shipping limit date).
SELECT
    (items.order_id || '-' || items.order_item_id)::VARCHAR AS order_item_key,
    items.order_id::VARCHAR AS order_id,
    items.order_item_id::NUMBER(38, 0) AS order_item_id,
    items.product_id::VARCHAR AS product_id,
    items.seller_id::VARCHAR AS seller_id,
    items.customer_id::VARCHAR AS customer_id,
    items.order_status::VARCHAR AS order_status,
    items."ORDER_PURCHASE_TIMESTAMP[DATE]"::DATE AS order_purchase_date,
    stg.shipping_limit_date::TIMESTAMP_NTZ AS shipping_limit_at,
    orders.order_delivered_carrier_date::TIMESTAMP_NTZ AS order_carrier_at,
    items.price::NUMBER(38, 2) AS price,
    items.freight_value::NUMBER(38, 2) AS freight_value,
    items.payment_value::NUMBER(38, 6) AS allocated_payment_value,
    IFF(
        orders.order_delivered_carrier_date IS NULL,
        NULL,
        orders.order_delivered_carrier_date <= stg.shipping_limit_date
    )::BOOLEAN AS is_shipped_within_limit
FROM {{ ref('fct_order_items') }} AS items
INNER JOIN {{ ref('stg_olist_order_items') }} AS stg
    ON items.order_id = stg.order_id
    AND items.order_item_id = stg.order_item_id
INNER JOIN {{ ref('stg_olist_orders') }} AS orders
    ON items.order_id = orders.order_id
