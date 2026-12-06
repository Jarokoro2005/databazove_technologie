SELECT education, rating_count, active_users, ROUND(avg_rating, 2) AS avg_rating
FROM {{ ref('rpt_ratings_by_education') }}
ORDER BY education_id
