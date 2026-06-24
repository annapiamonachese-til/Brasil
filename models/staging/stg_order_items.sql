with source as (
    select * from {{ source('olist_raw', 'order_items') }}
),

renamed as (
    select
        -- Pulizia e normalizzazione degli ID (rimozione spazi e minuscolo coerente)
        lower(trim("order_id")) as order_id,
        cast("order_item_id" as integer) as item_sequence_number,
        lower(trim("product_id")) as product_id,
        lower(trim("seller_id")) as seller_id,
        
        -- Conversione delle date in timestamp reali
        cast("shipping_limit_date" as timestamp) as shipping_limit_at, 
        
        -- Definizione rigorosa dei decimali finanziari
        cast("price" as number(10,2)) as price_amount,
        cast("freight_value" as number(10,2)) as freight_amount,
        
        -- Metadati di ingestion
        _LOADED_AT as _loaded_at,
        _SOURCE_FILE as _source_file
    from source
)

select * from renamed