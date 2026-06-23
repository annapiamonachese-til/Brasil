with source as (
    select * from {{ source('olist_raw', 'geolocation') }}
),

filtered_and_cast as (
    select
        "geolocation_zip_code_prefix" as zip_code_prefix,
        cast("geolocation_lat" as double) as latitude,
        cast("geolocation_lng" as double) as longitude
    from source
    -- Filtro coordinate entro i confini del Brasile derivate dal profiling
    where cast("geolocation_lat" as double) between -34.0 and 5.0
      and cast("geolocation_lng" as double) between -74.0 and -34.0
),

aggregated as (
    select
        zip_code_prefix,
        -- Aggregazione per rimuovere i duplicati e avere un solo punto medio per zip code
        avg(latitude) as latitude,
        avg(longitude) as longitude
    from filtered_and_cast
    group by zip_code_prefix
)

select * from aggregated