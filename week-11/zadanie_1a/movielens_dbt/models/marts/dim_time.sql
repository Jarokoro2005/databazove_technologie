SELECT
    TO_CHAR(t.rated_time, 'HH24MISS')::INT AS time_id,
    t.rated_time,
    EXTRACT(HOUR FROM t.rated_time)::INT AS hour,
    EXTRACT(MINUTE FROM t.rated_time)::INT AS minute,
    EXTRACT(SECOND FROM t.rated_time)::INT AS second,
    CASE
        WHEN EXTRACT(HOUR FROM t.rated_time) < 6 THEN 'night'
        WHEN EXTRACT(HOUR FROM t.rated_time) < 12 THEN 'morning'
        WHEN EXTRACT(HOUR FROM t.rated_time) < 18 THEN 'afternoon'
        ELSE 'evening'
    END AS time_of_day
FROM (
    SELECT DISTINCT DATE_TRUNC('second', rated_at)::TIME AS rated_time
    FROM {{ ref('stg_ratings') }}
) t
