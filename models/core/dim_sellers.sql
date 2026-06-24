{{ config(
    materialized='table'
) }}

with sellers as (
    select * from {{ ref('stg_sellers') }}
)

select
    seller_id,
    
    -- =========================================================================
    -- CHIAVE SURROGATA GEOGRAFICA BLINDATA:
    -- Usiamo COALESCE(..., 0) così se il CAP dello staging è NULL (perché era vuoto ''),
    -- viene sostituito da uno '0' temporaneo. Questo genera un hash MD5 valido
    -- che si collegherà perfettamente a dim_geography senza mandare in crash Snowflake!
    -- =========================================================================
    md5(cast(coalesce(seller_zip_code_prefix, 0) as varchar)) as geography_key,
    
    seller_city as city,
    seller_state as state
from sellers