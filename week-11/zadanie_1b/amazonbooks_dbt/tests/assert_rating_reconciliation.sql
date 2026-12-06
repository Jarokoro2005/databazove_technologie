-- Kazdy zdrojovy zaznam musi mat presne jeden ekvivalentny fakt.
SELECT COALESCE(r.rating_id, f.rating_id) AS rating_id
FROM {{ ref('stg_ratings') }} r
FULL JOIN {{ ref('fact_rating') }} f ON f.rating_id = r.rating_id
WHERE r.rating_id IS NULL OR f.rating_id IS NULL
   OR f.user_id IS DISTINCT FROM r.user_id OR f.isbn IS DISTINCT FROM r.isbn
   OR f.rating IS DISTINCT FROM r.rating
   OR f.date_id IS DISTINCT FROM TO_CHAR(r.rated_at, 'YYYYMMDD')::INT
   OR f.time_id IS DISTINCT FROM TO_CHAR(r.rated_at, 'HH24MISS')::INT
   OR f.rating_count IS DISTINCT FROM 1
   OR f.rating_percentage IS DISTINCT FROM ROUND(r.rating / 5.0 * 100, 2)
