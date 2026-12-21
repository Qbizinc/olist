-- models/bronze/stg_olist_order_reviews.sql
-- One row per (review_id, order_id). The source repeats some review_ids across orders and some
-- rows across loads; keep the latest answer per pair. TRY_ casts tolerate rows the CSV load split.
SELECT
    review_id,
    order_id,
    TRY_TO_NUMBER(review_score::VARCHAR) AS review_score,
    NULLIF(TRIM(review_comment_title::VARCHAR), '') AS review_comment_title,
    NULLIF(TRIM(review_comment_message::VARCHAR), '') AS review_comment_message,
    TRY_TO_TIMESTAMP_NTZ(review_creation_date::VARCHAR) AS review_creation_date,
    TRY_TO_TIMESTAMP_NTZ(review_answer_timestamp::VARCHAR) AS review_answer_timestamp
FROM {{ source('olist_raw_data', 'order_reviews') }}
WHERE review_id IS NOT NULL
    AND order_id IS NOT NULL
QUALIFY ROW_NUMBER() OVER (
    PARTITION BY review_id, order_id
    ORDER BY TRY_TO_TIMESTAMP_NTZ(review_answer_timestamp::VARCHAR) DESC NULLS LAST
) = 1
