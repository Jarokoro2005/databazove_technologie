WITH times AS (
    SELECT DISTINCT DATE_TRUNC('second', order_timestamp)::TIME AS full_time
    FROM {{ ref('stg_orders') }}
)
SELECT TO_CHAR(t.full_time, 'HH24MISS')::INT AS time_key, t.full_time,
       EXTRACT(MINUTE FROM t.full_time)::INT AS minute,
       EXTRACT(SECOND FROM t.full_time)::INT AS second,
       CASE WHEN EXTRACT(HOUR FROM t.full_time) < 12 THEN 'AM' ELSE 'PM' END AS am_pm,
       h.hour_key, p.part_of_day_key
FROM times t
JOIN {{ ref('sdim_hour') }} h ON h.hour = EXTRACT(HOUR FROM t.full_time)::INT
JOIN {{ ref('sdim_part_of_day') }} p ON p.part_of_day_key =
     CASE WHEN EXTRACT(HOUR FROM t.full_time) < 6 THEN 1
          WHEN EXTRACT(HOUR FROM t.full_time) < 12 THEN 2
          WHEN EXTRACT(HOUR FROM t.full_time) < 18 THEN 3 ELSE 4 END
