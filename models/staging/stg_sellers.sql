with source as (
    select * from {{ source('olist_raw', 'sellers') }}
),

renamed as (
    select
        "seller_id" as seller_id,
        cast("seller_zip_code_prefix" as integer) as seller_zip_code_prefix,
        "seller_city" as seller_city,
        "seller_state" as seller_state,
        _LOADED_AT as _loaded_at,
        _SOURCE_FILE as _source_file
    from source
)

select * from renamed