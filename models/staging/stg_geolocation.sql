with source as (
    select * from {{ source('olist_raw', 'geolocation') }}
),

filtered_and_cast as (
    select
        trim("geolocation_zip_code_prefix") as zip_code_prefix,
        
        -- Usiamo TRY_CAST per evitare il crash sulle stringhe vuote nelle coordinate
        try_cast(trim("geolocation_lat") as double) as latitude,
        try_cast(trim("geolocation_lng") as double) as longitude,
        
        upper(trim("geolocation_city")) as city,
        upper(trim("geolocation_state")) as state
    from source
    -- Applichiamo il filtro solo dove TRY_CAST ha estratto con successo un numero valido
    where try_cast(trim("geolocation_lat") as double) between -34.0 and 5.0
      and try_cast(trim("geolocation_lng") as double) between -74.0 and -34.0
),

aggregated as (
    select
        zip_code_prefix,
        max(city) as city,
        max(state) as state,
        avg(latitude) as latitude,
        avg(longitude) as longitude
    from filtered_and_cast
    group by zip_code_prefix
)

select * from aggregated