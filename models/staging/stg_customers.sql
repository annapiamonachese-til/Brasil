with source as (
    select * from {{ source('olist_raw', 'customers') }}
),

renamed as (
    select
        "customer_id" as customer_id,
        "customer_unique_id" as customer_unique_id,
        cast("customer_zip_code_prefix" as integer) as customer_zip_code_prefix,
        "customer_city" as customer_city,
        "customer_state" as customer_state,
        _LOADED_AT as _loaded_at,
        _SOURCE_FILE as _source_file
    from source
)

select * from renamed