SELECT DATE_TRUNC('month', d.full_date::TIMESTAMP)::DATE AS order_month,
       SUM(f.total_amount)::NUMERIC(14,2) AS total_sales,
       COUNT(DISTINCT f.order_id) AS order_count,
       SUM(f.quantity) AS quantity_sold,
       ROUND(SUM(f.total_amount) / NULLIF(COUNT(DISTINCT f.order_id), 0), 2) AS avg_order_value
FROM {{ ref('fact_sales') }} f
JOIN {{ ref('dim_date') }} d ON d.date_key = f.date_key
GROUP BY DATE_TRUNC('month', d.full_date::TIMESTAMP)::DATE
