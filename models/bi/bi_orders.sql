{{ config(
    materialized='view', 
    schema='BI', 
    snowflake_warehouse='COMPUTE_WH'
) }}

with orders as (
    -- Sistemata la ref con il nome esatto del tuo modello core!
    select * from {{ ref('fact_orders_satisfaction_summary') }}
),

enriched as (
    select
        o.order_id,
        c.customer_unique_id,
        c.state                             as customer_state,
        c.city                              as customer_city,
        o.order_status,
        o.purchased_at,
        date_trunc('month', o.purchased_at) as purchase_month,
        o.order_value,
        o.n_items,
        o.is_late_delivery,
        o.delivery_days,
        o.review_score
    from orders o
    left join {{ ref('dim_customers') }} c
        on o.customer_id = c.customer_id
)

select * from enriched