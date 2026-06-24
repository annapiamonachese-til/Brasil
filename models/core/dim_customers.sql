{{ config(
    materialized='table'
) }}

with customers as (
    select * from {{ ref('stg_customers') }}
)

select
    customer_id,
    customer_unique_id,
    
    -- =========================================================================
    -- CHIAVE SURROGATA GEOGRAFICA DEFINITIVA:
    -- Generiamo l'MD5 partendo dal CAP già pulito dallo staging.
    -- Usiamo COALESCE(..., 0) per dare un valore di fallback ai CAP mancanti,
    -- garantendo una JOIN perfetta e solida con dim_geography.
    -- =========================================================================
    md5(cast(coalesce(customer_zip_code_prefix, 0) as varchar)) as geography_key,
    
    customer_city as city,
    customer_state as state
from customers