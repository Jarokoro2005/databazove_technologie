SELECT rating_id, rating
FROM {{ ref('fact_rating') }}
WHERE rating IS NULL OR rating < 1 OR rating > 5
