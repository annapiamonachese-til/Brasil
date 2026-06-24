{{ config(
    materialized='table'
) }}

WITH date_spine AS (
    -- Generiamo una sequenza continua di giorni dal 2016 al 2020 per coprire Olist
    SELECT 
        DATEADD(day, SEQ4(), '2016-01-01'::DATE) AS date_day
    FROM TABLE(GENERATOR(ROWCOUNT => 2000))
),

final_dates AS (
    SELECT
        date_day AS date_key,
        EXTRACT(year FROM date_day) AS year,
        EXTRACT(month FROM date_day) AS month,
        EXTRACT(day FROM date_day) AS day,
        EXTRACT(quarter FROM date_day) AS quarter,
        EXTRACT(dayofweek FROM date_day) AS day_of_week,
        TO_CHAR(date_day, 'MMMM') AS month_name,
        TO_CHAR(date_day, 'DY') AS day_name,
        CASE WHEN EXTRACT(dayofweek FROM date_day) IN (0, 6) THEN TRUE ELSE FALSE END AS is_weekend
    FROM date_spine
    WHERE date_day <= '2020-12-31'::DATE
)

SELECT * FROM final_dates