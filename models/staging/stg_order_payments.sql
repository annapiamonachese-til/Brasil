with source as (
    select * from {{ source('olist_raw', 'order_payments') }}
),

renamed as (
    select
        "order_id" as order_id,
        cast("payment_sequential" as integer) as payment_sequential,
        "payment_type" as payment_type,
        cast("payment_installments" as integer) as payment_installments,
        cast("payment_value" as number(10,2)) as payment_value_amount,
        _LOADED_AT as _loaded_at,
        _SOURCE_FILE as _source_file
    from source
)

select * from renamed