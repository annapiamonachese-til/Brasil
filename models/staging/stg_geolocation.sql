with source as (
    select * from {{ source('olist_raw', 'geolocation') }}
),

filtered_and_cast as (
    select
        trim("geolocation_zip_code_prefix") as zip_code_prefix,
        cast("geolocation_lat" as double) as latitude,
        cast("geolocation_lng" as double) as longitude,
        -- Qui sì che servono UPPER e TRIM per il testo!
        upper(trim("geolocation_city")) as city,
        upper(trim("geolocation_state")) as state
    from source
    where cast("geolocation_lat" as double) between -34.0 and 5.0
      and cast("geolocation_lng" as double) between -74.0 and -34.0
),

aggregated as (
    select
        zip_code_prefix,
        max(city) as city,   -- Prende un nome città standardizzato per il CAP
        max(state) as state, -- Prende lo stato standardizzato per il CAP
        avg(latitude) as latitude,
        avg(longitude) as longitude
    from filtered_and_cast
    group by zip_code_prefix
)

select * from aggregated