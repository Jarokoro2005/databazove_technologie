SELECT DISTINCT EXTRACT(QUARTER FROM order_date)::INT AS quarter_key,
       EXTRACT(QUARTER FROM order_date)::INT AS quarter,
       'Q' || EXTRACT(QUARTER FROM order_date)::INT AS quarter_label
FROM {{ ref('stg_orders') }}
