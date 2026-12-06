SELECT sales_key
FROM {{ ref('fact_sales') }}
WHERE quantity <= 0 OR unit_price < 0 OR total_amount < 0
   OR total_amount <> ROUND(quantity * unit_price, 2)
