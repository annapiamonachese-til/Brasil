with source as (
    select * from {{ source('olist_raw', 'order_payments') }}
),

renamed as (
    select
        -- Pulizia dell'ID ordine
        lower(trim("order_id")) as order_id,
        
        -- Numeri sequenziali e rate rimangono come interi nativi
        cast("payment_sequential" as integer) as payment_sequential,
        
        -- Standardizzazione del tipo di pagamento (rimozione spazi e tutto in minuscolo)
        lower(trim("payment_type")) as payment_type,
        
        cast("payment_installments" as integer) as payment_installments,
        
        -- Definizione decimale finanziaria accurata per gli importi
        cast("payment_value" as number(10,2)) as payment_value_amount,
        
        -- Metadati di ingestion
        _LOADED_AT as _loaded_at,
        _SOURCE_FILE as _source_file
    from source
)

select * from renamed