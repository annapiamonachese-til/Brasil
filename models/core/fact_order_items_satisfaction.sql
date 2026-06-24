{{ config(
    materialized='table'
) }}

WITH order_items AS (
    SELECT * FROM {{ ref('stg_order_items') }}
),

orders AS (
    SELECT * FROM {{ ref('stg_orders') }}
),

reviews AS (
    SELECT * FROM {{ ref('stg_order_reviews') }}
),

final_join AS (
    SELECT
        -- Calcoliamo l'hash qui dentro
        MD5(CAST(COALESCE(oi.order_id, '') || '-' || CAST(COALESCE(oi.item_sequence_number, 0) AS VARCHAR) AS VARCHAR)) AS raw_key,
        
        oi.order_id,
        oi.item_sequence_number,
        oi.product_id,
        oi.seller_id,
        
        CAST(o.order_purchase_at AS DATE) AS order_date_key,
        
        oi.price_amount,
        oi.freight_amount,
        (oi.price_amount + oi.freight_amount) AS total_item_value,
        
        r.review_score,
        CASE 
            WHEN r.review_score >= 4 THEN 'Satisfied'
            WHEN r.review_score = 3 THEN 'Neutral'
            WHEN r.review_score IS NULL THEN 'No Review'
            ELSE 'Unsatisfied'
        END AS satisfaction_level

    FROM order_items oi
    LEFT JOIN orders o 
        ON oi.order_id = o.order_id
    LEFT JOIN reviews r 
        ON oi.order_id = r.order_id
)

-- =========================================================================
-- LA SOLUZIONE DEFINITIVA: 
-- Esplicitiamo la colonna con il nome esatto richiesto dallo schema.yml
-- senza usare il "SELECT *", così Snowflake è costretto a registrarla.
-- =========================================================================
SELECT 
    raw_key AS order_item_fact_key,
    order_id,
    item_sequence_number,
    product_id,
    seller_id,
    order_date_key,
    price_amount,
    freight_amount,
    total_item_value,
    review_score,
    satisfaction_level
FROM final_join
QUALIFY ROW_NUMBER() OVER (
    PARTITION BY order_item_fact_key 
    ORDER BY review_score DESC NULLS LAST
) = 1