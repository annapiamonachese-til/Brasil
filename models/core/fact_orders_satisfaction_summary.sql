{{ config(
    materialized='table'
) }}

WITH orders AS (
    SELECT * FROM {{ ref('stg_orders') }}
),

customers AS (
    SELECT * FROM {{ ref('stg_customers') }}
),

reviews AS (
    SELECT * FROM {{ ref('stg_order_reviews') }}
),

final_join AS (
    SELECT
        o.order_id,
        o.customer_id,
        
        -- Il CAP pulito ereditato dallo staging
        TRY_CAST(TRIM(c.customer_zip_code_prefix) AS INT) AS CUSTOMER_GEOGRAPHY_KEY,
        
        r.review_score,
        CASE 
            WHEN r.review_score >= 4 THEN 'Satisfied'
            WHEN r.review_score = 3 THEN 'Neutral'
            WHEN r.review_score IS NULL THEN 'No Review'
            ELSE 'Unsatisfied'
        END AS satisfaction_level

    FROM orders o
    LEFT JOIN customers c 
        ON o.customer_id = c.customer_id
    LEFT JOIN reviews r 
        ON o.order_id = r.order_id
)

SELECT * FROM final_join
-- =========================================================================
-- LA PROTEZIONE DAL FAN-OUT:
-- Se un ordine ha più di una recensione, la QUALIFY ne tiene solo una, 
-- garantendo che l'order_id resti unico e superi il test di dbt!
-- =========================================================================
QUALIFY ROW_NUMBER() OVER (
    PARTITION BY order_id 
    ORDER BY review_score DESC NULLS LAST -- Tiene il punteggio più alto o valido se ci sono duplicati
) = 1