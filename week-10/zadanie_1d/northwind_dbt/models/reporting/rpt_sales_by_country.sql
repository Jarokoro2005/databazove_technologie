SELECT co.country_key, co.country,
       SUM(f.total_amount)::NUMERIC(14,2) AS total_sales,
       COUNT(DISTINCT f.order_id) AS order_count,
       COUNT(DISTINCT f.customer_key) AS active_customers
FROM {{ ref('fact_sales') }} f
JOIN {{ ref('dim_customer') }} c ON c.customer_key = f.customer_key
JOIN {{ ref('sdim_country') }} co ON co.country_key = c.country_key
GROUP BY co.country_key, co.country
