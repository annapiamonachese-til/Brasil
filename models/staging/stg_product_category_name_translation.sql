with source as (
    select * from {{ source('olist_raw', 'product_category_name_translation') }}
),

renamed as (
    select
        -- Prendiamo la prima colonna, rimuoviamo gli spazi e forziamo il minuscolo
        lower(trim($1)) as product_category_name,
        
        -- Prendiamo la seconda colonna, rimuoviamo gli spazi e forziamo il minuscolo
        lower(trim($2)) as product_category_name_english,
        
        -- Metadati di ingestion
        _LOADED_AT as _loaded_at,
        _SOURCE_FILE as _source_file
    from source
)

select * from renamed