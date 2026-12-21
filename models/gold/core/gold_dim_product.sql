{{ config(alias='dim_product') }}
-- models/gold/core/gold_dim_product.sql (table GOLD.DIM_PRODUCT)
-- One row per product_id.
SELECT
    product_id::VARCHAR AS product_id,
    COALESCE(product_category_name_english, 'unknown')::VARCHAR AS product_category,
    product_category_name::VARCHAR AS product_category_name_pt,
    product_photos_qty::NUMBER(38, 0) AS product_photos_qty,
    product_weight_g::NUMBER(38, 0) AS product_weight_g,
    (product_length_cm * product_height_cm * product_width_cm)::NUMBER(38, 0) AS product_volume_cm3
FROM {{ ref('dim_product') }}
