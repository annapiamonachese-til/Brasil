with reviews as (
    select * from {{ ref('stg_order_reviews') }}
),

deduplicated_reviews as (
    select
        review_id,
        order_id,
        review_score,
        review_comment_title,
        review_comment_message,
        review_created_at,
        review_answered_at
    from reviews
    -- Keeps only the latest update for duplicate review IDs
    qualify row_number() over (partition by review_id order by review_answered_at desc) = 1
)

select
    review_id,
    order_id,
    -- Date foreign key to connect with dim_date
    cast(review_created_at as date) as review_date_key,
    review_score,
    review_comment_title,
    review_comment_message,
    review_created_at,
    review_answered_at,
    -- Metric: response time in days
    datediff('day', review_created_at, review_answered_at) as days_to_answer_review
from deduplicated_reviews