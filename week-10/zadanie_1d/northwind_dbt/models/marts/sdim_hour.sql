SELECT DISTINCT EXTRACT(HOUR FROM order_timestamp)::INT AS hour_key,
       EXTRACT(HOUR FROM order_timestamp)::INT AS hour,
       ((EXTRACT(HOUR FROM order_timestamp)::INT + 11) % 12) + 1 AS hour_12
FROM {{ ref('stg_orders') }}
