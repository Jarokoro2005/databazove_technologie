SELECT 'fact_sales nezachovala vsetky zdrojove polozky alebo sumu' AS problem
WHERE (SELECT COUNT(*) FROM {{ ref('fact_sales') }}) <> (SELECT COUNT(*) FROM {{ ref('stg_order_details') }})
   OR (SELECT COUNT(DISTINCT order_id) FROM {{ ref('fact_sales') }}) <> (SELECT COUNT(*) FROM {{ ref('stg_orders') }})
   OR (SELECT SUM(total_amount) FROM {{ ref('fact_sales') }}) IS DISTINCT FROM
      (SELECT SUM(total_amount) FROM {{ ref('stg_order_details') }})
