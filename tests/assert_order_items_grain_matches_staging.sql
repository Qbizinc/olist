-- SILVER and GOLD FCT_ORDER_ITEMS have exactly one row per staged order item.
WITH counts AS (
    SELECT
        (SELECT COUNT(*) FROM {{ ref('stg_olist_order_items') }}) AS staged,
        (SELECT COUNT(*) FROM {{ ref('fct_order_items') }}) AS silver,
        (SELECT COUNT(*) FROM {{ ref('gold_fct_order_items') }}) AS gold
)
SELECT * FROM counts WHERE silver <> staged OR gold <> staged
