with source as (
    select * from {{ source('olist_raw', 'orders') }}
),

renamed as (
    select
        "order_id" as order_id,
        "customer_id" as customer_id,
        "order_status" as order_status,
        -- Conversione delle stringhe in timestamp reali con protezione identificatori
        cast("order_purchase_timestamp" as timestamp) as purchase_at,
        cast("order_approved_at" as timestamp) as approved_at,
        cast("order_delivered_carrier_date" as timestamp) as delivered_carrier_at,
        cast("order_delivered_customer_date" as timestamp) as delivered_customer_at,
        cast("order_estimated_delivery_date" as timestamp) as estimated_delivery_at,
        -- Metadati di ingestion
        _LOADED_AT as _loaded_at,
        _SOURCE_FILE as _source_file
    from source
)

select * from renamed