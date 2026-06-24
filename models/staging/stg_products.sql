with source as (
    select * from {{ source('olist_raw', 'products') }}
),

renamed as (
    select
        -- Normalizzazione della chiave primaria del prodotto
        lower(trim("product_id")) as product_id,
        
        -- Pulizia profonda della categoria: trim, minuscolo e gestione stringhe vuote
        nullif(lower(trim("product_category_name")), '') as product_category_name,
        
        -- Misure fisiche protette con try_cast
        try_cast(trim("product_name_lenght") as integer) as product_name_length, 
        try_cast(trim("product_description_lenght") as integer) as product_description_length, 
        try_cast(trim("product_photos_qty") as integer) as product_photos_quantity,
        try_cast(trim("product_weight_g") as number(10,2)) as product_weight_g,
        try_cast(trim("product_length_cm") as number(10,2)) as product_length_cm,
        try_cast(trim("product_height_cm") as number(10,2)) as product_height_cm,
        try_cast(trim("product_width_cm") as number(10,2)) as product_width_cm,
        
        -- Metadati di ingestion
        _LOADED_AT as _loaded_at,
        _SOURCE_FILE as _source_file
    from source
    -- =========================================================================
    -- LA CORREZIONE PER I PRODOTTI DUPLICATI:
    -- Tiene solo una riga per ogni product_id basandosi sull'ultimo caricamento
    -- =========================================================================
    qualify row_number() over (
        partition by lower(trim("product_id")) 
        order by _LOADED_AT desc
    ) = 1
)

select * from renamed