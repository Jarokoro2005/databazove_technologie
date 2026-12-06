SELECT DISTINCT
       (EXTRACT(DAY FROM order_date)::INT * 10 + EXTRACT(ISODOW FROM order_date)::INT) AS day_key,
       EXTRACT(DAY FROM order_date)::INT AS day,
       EXTRACT(ISODOW FROM order_date)::INT AS day_of_week,
       EXTRACT(ISODOW FROM order_date) IN (6, 7) AS is_weekend
FROM {{ ref('stg_orders') }}
