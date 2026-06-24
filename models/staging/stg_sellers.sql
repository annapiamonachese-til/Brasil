with source as (
    select * from {{ source('olist_raw', 'sellers') }}
),

renamed as (
    select
        -- Normalizzazione dell'ID
        lower(trim("seller_id")) as seller_id,
        
        -- Mettiamo in sicurezza il CAP con il try_cast per evitare l'errore del codice vuoto
        try_cast(trim("seller_zip_code_prefix") as integer) as seller_zip_code_prefix,
        
        "seller_city" as seller_city,
        "seller_state" as seller_state,
        _LOADED_AT as _loaded_at,
        _SOURCE_FILE as _source_file
    from source
    -- =========================================================================
    -- LA CORREZIONE SINTATTICA: 
    -- La fionda della QUALIFY va inserita direttamente qui, dove nascono le colonne!
    -- =========================================================================
    qualify row_number() over (
        partition by lower(trim("seller_id")) 
        order by _LOADED_AT desc
    ) = 1
)

select * from renamed