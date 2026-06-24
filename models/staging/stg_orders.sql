with source as (
    select * from {{ source('olist_raw', 'orders') }}
),

renamed as (
    select
        -- Normalizzazione della chiave primaria dell'ordine
        lower(trim("order_id")) as order_id,
        
        "customer_id" as customer_id,
        "order_status" as order_status,
        
        -- Conversione delle varie date...
        cast("order_purchase_timestamp" as timestamp) as order_purchase_at,
        -- ... (mantieni le tue altre colonne intatte) ...
        
        _LOADED_AT as _loaded_at,
        _SOURCE_FILE as _source_file
    from source
    -- =========================================================================
    -- LA SOLUZIONE PER GLI ORDINI DUPLICATI:
    -- Isola ogni order_id ed elimina i doppioni tenendo la riga più recente
    -- =========================================================================
    qualify row_number() over (
        partition by lower(trim("order_id")) 
        order by _LOADED_AT desc
    ) = 1
)

select * from renamed