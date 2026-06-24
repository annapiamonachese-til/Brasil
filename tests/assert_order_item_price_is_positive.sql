-- Questo test fallisce se trova articoli con prezzo negativo o zero
SELECT
    order_id,
    item_sequence_number,
    price_amount
FROM {{ ref('stg_order_items') }}
WHERE price_amount <= 0