{{ config(
    materialized='table'
) }}

WITH geolocation AS (
    -- Peschiamo i dati grezzi o di staging della geografia
    -- (Usa il nome esatto del tuo modello di staging se ne hai uno, es. ref('stg_geography'))
    SELECT * FROM {{ source('olist_raw', 'geolocation') }}
),

final_join AS (
    SELECT
        -- Generiamo la chiave primaria surrogata tramite l'hash MD5 del CAP
        MD5(CAST(COALESCE("geolocation_zip_code_prefix", 0) AS VARCHAR)) AS geography_key,
        
        "geolocation_zip_code_prefix" AS zip_code_prefix,
        "geolocation_city" AS city,
        "geolocation_state" AS state
    FROM geolocation
)

SELECT 
    geography_key,
    zip_code_prefix,
    city,
    state
FROM final_join
-- =========================================================================
-- LA PROTEZIONE PER LA DIMENSIONE GEOGRAFICA:
-- Elimina i CAP duplicati tenendo un solo record univoco per geography_key
-- =========================================================================
QUALIFY ROW_NUMBER() OVER (
    PARTITION BY geography_key 
    ORDER BY city, state
) = 1