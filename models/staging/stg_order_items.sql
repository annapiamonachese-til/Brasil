with source as (
    select * from {{ source('olist_raw', 'order_items') }}
),

renamed as (
    select
        "order_id" as order_id,
        cast("order_item_id" as integer) as item_sequence_number,
        "product_id" as product_id,
        "seller_id" as seller_id,
        -- Invertito da limit_shipping_date a shipping_limit_date come da sorgente Kaggle
        cast("shipping_limit_date" as timestamp) as shipping_limit_at, 
        cast("price" as number(10,2)) as price_amount,
        cast("freight_value" as number(10,2)) as freight_amount,
        _LOADED_AT as _loaded_at,
        _SOURCE_FILE as _source_file
    from source
)

select * from renamed