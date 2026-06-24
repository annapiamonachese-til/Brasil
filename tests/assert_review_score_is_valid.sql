-- Questo test fallisce se ci sono voti fuori dal range 1-5
SELECT
    review_id,
    review_score
FROM {{ ref('stg_order_reviews') }}
WHERE review_score < 1 OR review_score > 5