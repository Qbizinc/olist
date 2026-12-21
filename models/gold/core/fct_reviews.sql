-- models/gold/core/fct_reviews.sql
-- One row per review of an order (review_id, order_id).
SELECT
    (reviews.review_id || '-' || reviews.order_id)::VARCHAR AS review_key,
    reviews.review_id::VARCHAR AS review_id,
    reviews.order_id::VARCHAR AS order_id,
    orders.customer_id::VARCHAR AS customer_id,
    reviews.review_score::NUMBER(1, 0) AS review_score,
    (reviews.review_comment_message IS NOT NULL)::BOOLEAN AS has_comment,
    reviews.review_creation_date::DATE AS review_created_date,
    reviews.review_answer_timestamp::TIMESTAMP_NTZ AS review_answered_at
FROM {{ ref('stg_olist_order_reviews') }} AS reviews
INNER JOIN {{ ref('stg_olist_orders') }} AS orders
    ON reviews.order_id = orders.order_id
