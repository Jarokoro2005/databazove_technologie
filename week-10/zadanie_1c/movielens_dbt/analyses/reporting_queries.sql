-- Mesacny report: ciarovy graf, X = rating_month, Y = rating_count.
-- Nazov pohladu je rpt_ratings_by_month podla nazvu modelu v zadani.
SELECT rating_month::DATE AS rating_month, rating_count
FROM dbt_reporting.rpt_ratings_by_month
ORDER BY rating_month;

-- Top 10 filmov s aspon 100 hodnoteniami: stlpcovy graf.
-- X = title, Y = avg_rating. Pri zhode rozhoduje pocet hlasov a movie_id.
SELECT movie_id, title, rating_count, avg_rating
FROM dbt_reporting.rpt_movie_ratings
WHERE rating_count >= 100
ORDER BY avg_rating DESC, rating_count DESC, movie_id
LIMIT 10;

-- Vekove skupiny: stlpcovy graf, X = age_group, Y = avg_rating.
SELECT age_group, rating_count, avg_rating, active_users
FROM dbt_reporting.rpt_ratings_by_age_group
ORDER BY
    CASE
        WHEN age_group = 'Under 18' THEN 0
        WHEN age_group ~ '^[0-9]+' THEN SUBSTRING(age_group FROM '^[0-9]+')::INT
        ELSE 999
    END,
    age_group;
