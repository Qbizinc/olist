-- models/silver/dim_customer.sql
-- One row per customer_id. Olist issues a new customer_id per order; customer_unique_id is the
-- person. Coordinates are the average of the customer's zip prefix.
SELECT
    customers.customer_id,
    customers.customer_unique_id,
    customers.customer_zip_code_prefix,
    customers.customer_city,
    customers.customer_state,
    CONCAT(customers.customer_city, ', ', customers.customer_state) AS customer_city_state,
    geo.geolocation_lat,
    geo.geolocation_lng
FROM {{ ref('stg_olist_customers') }} AS customers
LEFT JOIN {{ ref('geolocation_by_zip') }} AS geo
    ON customers.customer_zip_code_prefix = geo.zip_code_prefix
