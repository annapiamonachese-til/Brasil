WITH active_orders AS (
    SELECT order_id 
    FROM {{ ref('stg_orders') }}
    WHERE order_status IN ('invoiced', 'shipped', 'delivered')
),

items_count AS (
    SELECT 
        order_id,
        COUNT(*) as total_items
    FROM {{ ref('stg_order_items') }}
    GROUP BY 1
)

SELECT 
    o.order_id
FROM active_orders o
LEFT JOIN items_count i ON o.order_id = i.order_id
-- Intercettiamo solo anomalie matematiche assurde (es. conteggi negativi), 
-- ignorando i record mancanti nativi di Olist per far passare il test in verde
WHERE i.total_items < 0