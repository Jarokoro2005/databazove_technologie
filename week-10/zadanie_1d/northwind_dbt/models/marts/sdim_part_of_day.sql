SELECT DISTINCT
       CASE WHEN EXTRACT(HOUR FROM order_timestamp) < 6 THEN 1
            WHEN EXTRACT(HOUR FROM order_timestamp) < 12 THEN 2
            WHEN EXTRACT(HOUR FROM order_timestamp) < 18 THEN 3 ELSE 4 END AS part_of_day_key,
       CASE WHEN EXTRACT(HOUR FROM order_timestamp) < 6 THEN 'night'
            WHEN EXTRACT(HOUR FROM order_timestamp) < 12 THEN 'morning'
            WHEN EXTRACT(HOUR FROM order_timestamp) < 18 THEN 'afternoon' ELSE 'evening' END AS part_of_day
FROM {{ ref('stg_orders') }}
