{{ config(indexes=[{'columns': ['date_id'], 'unique': true}]) }}
WITH bounds AS (
    SELECT MIN(rated_at)::DATE AS first_date, MAX(rated_at)::DATE AS last_date
    FROM {{ ref('stg_ratings') }}
), dates AS (
    SELECT g.day::DATE AS full_date
    FROM bounds b
    CROSS JOIN LATERAL GENERATE_SERIES(b.first_date::TIMESTAMP, b.last_date::TIMESTAMP, INTERVAL '1 day') AS g(day)
)
SELECT TO_CHAR(full_date, 'YYYYMMDD')::INT AS date_id, full_date,
       EXTRACT(YEAR FROM full_date)::INT AS year,
       EXTRACT(QUARTER FROM full_date)::INT AS quarter,
       EXTRACT(MONTH FROM full_date)::INT AS month,
       EXTRACT(DAY FROM full_date)::INT AS day,
       EXTRACT(ISODOW FROM full_date)::INT AS day_of_week,
       EXTRACT(ISODOW FROM full_date) IN (6, 7) AS is_weekend
FROM dates
