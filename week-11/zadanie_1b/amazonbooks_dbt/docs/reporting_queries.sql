-- Spustajte v pgAdmin Query Tool nad databazou amazonbooks_dbt.
-- Ciara: X=rating_month, Y=rating_count.
SELECT rating_month, rating_count, ROUND(avg_rating, 2) AS avg_rating
FROM dbt_reporting.rpt_ratings_by_month
ORDER BY rating_month;

-- Vodorovne stlpce: nazov knihy a avg_rating. Remizy rozlisuje pocet hlasov a ISBN.
SELECT isbn, title, author, rating_count, ROUND(avg_rating, 2) AS avg_rating
FROM dbt_reporting.rpt_book_ratings
WHERE rating_count >= 2
ORDER BY avg_rating DESC, rating_count DESC, isbn
LIMIT 10;

-- Stlpce: X=education, Y=avg_rating. rating_count uvadza velkost vzorky.
SELECT education, rating_count, active_users, ROUND(avg_rating, 2) AS avg_rating
FROM dbt_reporting.rpt_ratings_by_education
ORDER BY education_id;
