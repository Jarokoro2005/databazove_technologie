SELECT c.category_key, c.category_name,
       SUM(f.total_amount)::NUMERIC(14,2) AS total_sales,
       SUM(f.quantity) AS quantity_sold,
       COUNT(DISTINCT f.order_id) AS order_count
FROM {{ ref('fact_sales') }} f
JOIN {{ ref('dim_product') }} p ON p.product_key = f.product_key
JOIN {{ ref('sdim_category') }} c ON c.category_key = p.category_key
GROUP BY c.category_key, c.category_name
