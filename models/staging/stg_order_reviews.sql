with source as (
    select * from {{ source('olist_raw', 'order_reviews') }}
),

renamed as (
    select
        -- Normalizzazione degli ID in minuscolo pulito
        lower(trim("review_id")) as review_id,
        lower(trim("order_id")) as order_id,
        
        -- =========================================================================
        -- LA CORREZIONE MAGICA: 
        -- Usiamo TRY_CAST così se incontra '' restituisce NULL invece di crashare!
        -- =========================================================================
        try_cast(trim("review_score") as integer) as review_score,
        
        -- Pulizia profonda: trim, minuscolo e conversione delle stringhe vuote in NULL
        nullif(lower(trim("review_comment_title")), '') as review_comment_title,
        nullif(lower(trim("review_comment_message")), '') as review_comment_message,
        
        -- Conversione delle date in timestamp
        cast("review_creation_date" as timestamp) as review_created_at,
        cast("review_answer_timestamp" as timestamp) as review_answered_at,
        
        -- Metadati di ingestion
        _LOADED_at as _loaded_at,
        _SOURCE_FILE as _source_file
    from source
)

select * from renamed