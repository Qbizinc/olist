{{ config(alias='dim_customer') }}
-- models/gold/core/gold_dim_customer.sql (table GOLD.DIM_CUSTOMER)
-- One row per customer_id. customer_unique_id identifies the person across orders.
SELECT
    customer_id::VARCHAR AS customer_id,
    customer_unique_id::VARCHAR AS customer_unique_id,
    customer_zip_code_prefix::VARCHAR AS customer_zip_code_prefix,
    customer_city::VARCHAR AS customer_city,
    customer_state::VARCHAR AS customer_state,
    geolocation_lat::FLOAT AS customer_lat,
    geolocation_lng::FLOAT AS customer_lng
FROM {{ ref('dim_customer') }}
