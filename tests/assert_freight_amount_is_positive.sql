SELECT
    order_id,
    item_sequence_number,
    freight_amount
FROM {{ ref('stg_order_items') }}
WHERE freight_amount < 0