WITH totals AS (
    SELECT SUM(total_amount) AS amount, SUM(quantity) AS quantity, COUNT(DISTINCT order_id) AS orders
    FROM {{ ref('fact_sales') }}
)
SELECT 'mesacny report' AS problem FROM totals
WHERE amount IS DISTINCT FROM (SELECT SUM(total_sales) FROM {{ ref('rpt_sales_by_month') }})
   OR quantity IS DISTINCT FROM (SELECT SUM(quantity_sold) FROM {{ ref('rpt_sales_by_month') }})
   OR orders IS DISTINCT FROM (SELECT SUM(order_count) FROM {{ ref('rpt_sales_by_month') }})
UNION ALL
SELECT 'report kategorii' FROM totals
WHERE amount IS DISTINCT FROM (SELECT SUM(total_sales) FROM {{ ref('rpt_sales_by_category') }})
   OR quantity IS DISTINCT FROM (SELECT SUM(quantity_sold) FROM {{ ref('rpt_sales_by_category') }})
UNION ALL
SELECT 'report krajin' FROM totals
WHERE amount IS DISTINCT FROM (SELECT SUM(total_sales) FROM {{ ref('rpt_sales_by_country') }})
   OR orders IS DISTINCT FROM (SELECT SUM(order_count) FROM {{ ref('rpt_sales_by_country') }})
