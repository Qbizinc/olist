-- models/silver/dim_sellers.sql
-- One row per seller_id. Coordinates are the average of the seller's zip prefix.
SELECT
    sellers.seller_id,
    sellers.seller_zip_code_prefix,
    LPAD(sellers.seller_zip_code_prefix::VARCHAR, 5, '0') AS seller_zip_code_fixed,
    sellers.seller_city,
    sellers.seller_state,
    CONCAT(COALESCE(sellers.seller_city, ''), ', ', COALESCE(sellers.seller_state, '')) AS seller_city_state,
    geo.geolocation_lat,
    geo.geolocation_lng
FROM {{ ref('stg_olist_sellers') }} AS sellers
LEFT JOIN {{ ref('geolocation_by_zip') }} AS geo
    ON sellers.seller_zip_code_prefix = geo.zip_code_prefix
