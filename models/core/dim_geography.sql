{{ config(
    materialized='table'
) }}

with geo_source as (
    select * from {{ ref('stg_geolocation') }}
),

customers_geo as (
    select distinct 
        customer_zip_code_prefix as zip_code_prefix,
        customer_city as city,
        customer_state as state
    from {{ ref('stg_customers') }}
),

sellers_geo as (
    select distinct 
        seller_zip_code_prefix as zip_code_prefix,
        seller_city as city,
        seller_state as state
    from {{ ref('stg_sellers') }}
),

-- Uniamo i CAP per non perdere nessuna località
combined_zip as (
    select zip_code_prefix, city, state from customers_geo
    union
    select zip_code_prefix, city, state from sellers_geo
)

select
    -- Generiamo una chiave primaria unica (Surrogate Key) basata sul CAP
    md5(cast(coalesce(c.zip_code_prefix, '') as varchar)) as geography_key,
    c.zip_code_prefix,
    c.city,
    c.state,
    g.latitude,
    g.longitude
from combined_zip c
left join geo_source g on c.zip_code_prefix = g.zip_code_prefix