with sellers as (
    select * from {{ ref('stg_sellers') }}
)

select
    seller_id,
    -- Foreign key linking directly to dim_geography
    md5(cast(coalesce(seller_zip_code_prefix, '') as varchar)) as geography_key
from sellers