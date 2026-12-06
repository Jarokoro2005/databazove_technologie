SELECT title, avg_rating
FROM dbt_reporting.rpt_movie_ratings
WHERE rating_count >= 100
ORDER BY avg_rating DESC, rating_count DESC, movie_id
LIMIT 10;
