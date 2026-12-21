-- models/gold/core/dim_seller.sql
-- One row per seller_id, with how the seller was acquired when it came through the marketing
-- funnel (Airflow-landed MQLs and closed deals).
SELECT
    sellers.seller_id::VARCHAR AS seller_id,
    sellers.seller_zip_code_fixed::VARCHAR AS seller_zip_code_prefix,
    sellers.seller_city::VARCHAR AS seller_city,
    sellers.seller_state::VARCHAR AS seller_state,
    sellers.geolocation_lat::FLOAT AS seller_lat,
    sellers.geolocation_lng::FLOAT AS seller_lng,
    (leads.mql_id IS NOT NULL)::BOOLEAN AS is_marketing_acquired,
    leads.mql_id::VARCHAR AS mql_id,
    leads.origin::VARCHAR AS acquisition_origin,
    leads.business_segment::VARCHAR AS business_segment,
    leads.lead_type::VARCHAR AS lead_type,
    leads.won_date::DATE AS won_date
FROM {{ ref('dim_sellers') }} AS sellers
LEFT JOIN {{ ref('dim_marketing_lead') }} AS leads
    ON sellers.seller_id = leads.seller_id
    AND leads.is_closed
QUALIFY ROW_NUMBER() OVER (PARTITION BY sellers.seller_id ORDER BY leads.won_date) = 1
