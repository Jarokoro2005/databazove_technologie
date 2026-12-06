-- V pgAdmin pouzite dbt_reporting.rpt_ratings_by_month namiesto ref().
SELECT rating_month, rating_count, ROUND(avg_rating, 2) AS avg_rating
FROM {{ ref('rpt_ratings_by_month') }}
ORDER BY rating_month
