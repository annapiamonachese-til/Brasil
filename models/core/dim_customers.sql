with customers as (
    select * from {{ ref('stg_customers') }}
)

select
    customer_id,
    customer_unique_id,
    -- Foreign key to link directly to dim_geography
    md5(cast(coalesce(customer_zip_code_prefix, '') as varchar)) as geography_key
from customers