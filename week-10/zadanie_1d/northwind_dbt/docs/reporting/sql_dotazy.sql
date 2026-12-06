-- Graf 1: Line Chart. X = order_month, Y = total_sales.
SELECT order_month, total_sales
FROM dbt_reporting.rpt_sales_by_month
ORDER BY order_month;

-- Graf 2: Bar Chart. X = category_name, Y = total_sales.
SELECT category_name, total_sales
FROM dbt_reporting.rpt_sales_by_category
ORDER BY total_sales DESC, category_key;

-- Graf 3: Bar Chart. X = country, Y = total_sales. Top 10 krajin zakaznikov.
SELECT country, total_sales
FROM dbt_reporting.rpt_sales_by_country
ORDER BY total_sales DESC, country
LIMIT 10;
