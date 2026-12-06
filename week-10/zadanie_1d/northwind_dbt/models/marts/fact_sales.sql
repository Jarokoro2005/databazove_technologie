{{ config(indexes=[
    {'columns': ['sales_key'], 'unique': true},
    {'columns': ['order_id']},
    {'columns': ['date_key']},
    {'columns': ['time_key']},
    {'columns': ['customer_key']},
    {'columns': ['employee_key']},
    {'columns': ['product_key']},
    {'columns': ['shipper_key']}
]) }}

SELECT od.order_detail_id AS sales_key, o.order_id, od.order_detail_id,
       d.date_key, t.time_key, c.customer_key, e.employee_key, p.product_key, s.shipper_key,
       od.quantity, od.unit_price, od.total_amount
FROM {{ ref('stg_order_details') }} od
JOIN {{ ref('stg_orders') }} o ON o.order_id = od.order_id
JOIN {{ ref('dim_date') }} d ON d.full_date = o.order_date
JOIN {{ ref('dim_time') }} t ON t.full_time = DATE_TRUNC('second', o.order_timestamp)::TIME
JOIN {{ ref('dim_customer') }} c ON c.customer_id = o.customer_id
JOIN {{ ref('dim_employee') }} e ON e.employee_id = o.employee_id
JOIN {{ ref('dim_product') }} p ON p.product_id = od.product_id
JOIN {{ ref('dim_shipper') }} s ON s.shipper_id = o.shipper_id
