SELECT
    TO_CHAR(d.rated_date, 'YYYYMMDD')::INT AS date_id,
    d.rated_date AS rated_at,
    EXTRACT(DAY FROM d.rated_date)::INT AS day,
    EXTRACT(MONTH FROM d.rated_date)::INT AS month,
    EXTRACT(YEAR FROM d.rated_date)::INT AS year,
    EXTRACT(ISODOW FROM d.rated_date)::INT AS date_of_week,
    TO_CHAR(d.rated_date, 'FMDay') AS day_name,
    EXTRACT(WEEK FROM d.rated_date)::INT AS week,
    TO_CHAR(d.rated_date, 'FMMonth') AS month_name,
    EXTRACT(QUARTER FROM d.rated_date)::INT AS quartar
FROM (
    SELECT DISTINCT rated_at::DATE AS rated_date
    FROM {{ ref('stg_ratings') }}
) d
