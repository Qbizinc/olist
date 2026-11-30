-- models/silver/dim_product.sql
-- One row per product_id.
SELECT
    product_id,
    product_category_name,
    product_category_name_english,
    product_name_length,
    product_description_length,
    product_photos_qty,
    COALESCE(product_photos_qty > 1, FALSE) AS has_multiple_photos,
    product_weight_g,
    product_length_cm,
    product_height_cm,
    product_width_cm
FROM {{ ref('stg_olist_products') }}
