-- models/silver/geolocation_by_zip.sql
-- One row per zip code prefix. The source has about 53 points per prefix; joining it directly
-- multiplies customers and sellers, so dims join this instead.
SELECT
    geolocation_zip_code_prefix AS zip_code_prefix,
    AVG(geolocation_lat) AS geolocation_lat,
    AVG(geolocation_lng) AS geolocation_lng,
    MODE(geolocation_city) AS geolocation_city,
    MODE(geolocation_state) AS geolocation_state,
    COUNT(*) AS source_points
FROM {{ ref('stg_olist_geolocation') }}
GROUP BY geolocation_zip_code_prefix
