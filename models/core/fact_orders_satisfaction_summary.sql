with orders as (
    select * from {{ ref('stg_orders') }}
),

payments as (
    select
        order_id,
        count(payment_sequential) as total_payment_methods,
        sum(payment_value_amount) as total_order_amount,
        max(payment_installments) as max_payment_installments
    from {{ ref('stg_order_payments') }}
    group by order_id
),

reviews as (
    select
        order_id,
        avg(review_score) as avg_order_review_score
    from {{ ref('stg_order_reviews') }}
    group by order_id
),

customers as (
    select * from {{ ref('stg_customers') }}
)

select
    o.order_id,
    o.customer_id,
    -- Forziamo l'output dell'MD5 a rimanere un VARCHAR pulito per Snowflake
    cast(md5(cast(coalesce(c.customer_zip_code_prefix, '') as varchar)) as varchar) as customer_geography_key,
    cast(o.purchase_at as date) as order_date_key,
    o.order_status,
    coalesce(p.total_order_amount, 0) as total_order_amount,
    coalesce(p.total_payment_methods, 0) as total_payment_methods,
    coalesce(p.max_payment_installments, 0) as max_payment_installments,
    r.avg_order_review_score
from orders o
left join payments p on o.order_id = p.order_id
left join reviews r on o.order_id = r.order_id
left join customers c on o.customer_id = c.customer_id