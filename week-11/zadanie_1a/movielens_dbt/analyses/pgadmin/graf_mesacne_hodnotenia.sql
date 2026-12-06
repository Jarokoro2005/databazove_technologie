SELECT rating_month::DATE AS rating_month, rating_count
FROM dbt_reporting.rpt_ratings_by_month
ORDER BY rating_month;
