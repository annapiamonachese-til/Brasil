-- Controlliamo solo le colonne sicure che hai già nello staging:
-- Il test fallisce se ci sono ordini con una data di acquisto futura rispetto a oggi
SELECT
    order_id,
    order_purchase_at
FROM {{ ref('stg_orders') }}
WHERE order_purchase_at > CURRENT_TIMESTAMP()