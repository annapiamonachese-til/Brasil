{{ config(
    materialized='table'
) }}

WITH order_items AS (
    SELECT * FROM {{ ref('stg_order_items') }}
),

products AS (
    SELECT * FROM {{ ref('stg_products') }}
),

reviews AS (
    SELECT * FROM {{ ref('stg_order_reviews') }}
),

translation AS (
    SELECT * FROM {{ ref('stg_product_category_name_translation') }}
),

final_join AS (
    SELECT
        oi.order_id,
        oi.product_id,
        r.review_id,
        r.review_score,
        
        p.product_category_name AS product_category_name_pt,
        COALESCE(t.product_category_name_english, p.product_category_name) AS product_category_name_english,
        
        COALESCE(p.product_name_length, 0) AS product_name_length,
        COALESCE(p.product_description_length, 0) AS product_description_length,
        COALESCE(p.product_photos_quantity, 0) AS product_photos_quantity,
        COALESCE(p.product_weight_g, 0) AS product_weight_g,
        COALESCE(p.product_length_cm, 0) AS product_length_cm,
        COALESCE(p.product_height_cm, 0) AS product_height_cm,
        COALESCE(p.product_width_cm, 0) AS product_width_cm
        
    FROM order_items oi
    LEFT JOIN products p 
        ON oi.product_id = p.product_id
    LEFT JOIN reviews r 
        ON oi.order_id = r.order_id
    LEFT JOIN translation t 
        ON p.product_category_name = t.product_category_name
    -- Escludiamo i record dove non c'è una recensione associata, per ripulire il grain
    WHERE r.review_id IS NOT NULL
)

SELECT * FROM final_join
-- =========================================================================
-- LA SOLUZIONE PER L'UNICITÀ DI REVIEW_ID:
-- Impedisce il fan-out dovuto ai molteplici prodotti dello stesso ordine,
-- tenendo un solo record per ogni ID recensione.
-- =========================================================================
QUALIFY ROW_NUMBER() OVER (
    PARTITION BY review_id 
    ORDER BY order_id, product_id
) = 1