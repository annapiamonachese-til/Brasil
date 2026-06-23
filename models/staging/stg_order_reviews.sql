with source as (
    select * from {{ source('olist_raw', 'order_reviews') }}
),

renamed as (
    select
        "review_id" as review_id,
        "order_id" as order_id,
        cast("review_score" as integer) as review_score,
        nullif(trim("review_comment_title"), '') as review_comment_title,
        nullif(trim("review_comment_message"), '') as review_comment_message,
        cast("review_creation_date" as timestamp) as review_created_at,
        cast("review_answer_timestamp" as timestamp) as review_answered_at,
        _LOADED_AT as _loaded_at,
        _SOURCE_FILE as _source_file
    from source
)

select * from renamed