with dates as (
    select distinct 
        cast(purchase_at as date) as date_day
    from {{ ref('stg_orders') }}
    where purchase_at is not null
)

select
    date_day as date_key,
    year(date_day) as year_number,
    month(date_day) as month_number,
    monthname(date_day) as month_name,
    dayofweek(date_day) as day_of_week_number,
    dayname(date_day) as day_name,
    -- Useful for seeing if review scores drop on orders made over weekends
    case when dayofweek(date_day) in (6, 0) then 'weekend' else 'weekday' end as day_type
from dates