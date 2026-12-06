SELECT TRIM(od.orderdetailid)::INT AS order_detail_id,
       TRIM(od.orderid)::INT AS order_id,
       TRIM(od.productid)::INT AS product_id,
       TRIM(od.quantity)::INT AS quantity,
       p.unit_price,
       ROUND(TRIM(od.quantity)::INT * p.unit_price, 2)::NUMERIC(14,2) AS total_amount
FROM {{ source('bronze', 'orderdetails') }} od
JOIN {{ ref('stg_products') }} p ON p.product_id = TRIM(od.productid)::INT
