with source as (
    select * from {{ source('olist_raw', 'products') }}
),

renamed as (
    select
        -- Normalizzazione della chiave primaria del prodotto
        lower(trim("product_id")) as product_id,
        
        -- Pulizia profonda della categoria: trim, minuscolo e gestione stringhe vuote
        nullif(lower(trim("product_category_name")), '') as product_category_name,
        
        -- Misure fisiche e caratteristiche convertite nei tipi corretti
        cast("product_name_lenght" as integer) as product_name_length, 
        cast("product_description_lenght" as integer) as product_description_length, 
        cast("product_photos_qty" as integer) as product_photos_quantity,
        cast("product_weight_g" as number(10,2)) as product_weight_g,
        cast("product_length_cm" as number(10,2)) as product_length_cm,
        cast("product_height_cm" as number(10,2)) as product_height_cm,
        cast("product_width_cm" as number(10,2)) as product_width_cm,
        
        -- Metadati di ingestion
        _LOADED_AT as _loaded_at,
        _SOURCE_FILE as _source_file
    from source
)

select * from renamed