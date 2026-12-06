WITH dates AS (
    SELECT DISTINCT order_date FROM {{ ref('stg_orders') }}
)
SELECT TO_CHAR(d.order_date, 'YYYYMMDD')::INT AS date_key,
       d.order_date AS full_date,
       EXTRACT(YEAR FROM d.order_date)::INT AS year,
       EXTRACT(WEEK FROM d.order_date)::INT AS week,
       dy.day_key, m.month_key, q.quarter_key
FROM dates d
JOIN {{ ref('sdim_day') }} dy
  ON dy.day_key = EXTRACT(DAY FROM d.order_date)::INT * 10 + EXTRACT(ISODOW FROM d.order_date)::INT
JOIN {{ ref('sdim_month') }} m ON m.month_key = EXTRACT(MONTH FROM d.order_date)::INT
JOIN {{ ref('sdim_quarter') }} q ON q.quarter_key = EXTRACT(QUARTER FROM d.order_date)::INT
