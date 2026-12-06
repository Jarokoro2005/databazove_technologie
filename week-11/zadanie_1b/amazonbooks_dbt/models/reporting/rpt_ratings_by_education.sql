SELECT u.education_id, u.education,
       COUNT(*) AS rating_count, COUNT(DISTINCT r.user_id) AS active_users,
       ROUND(AVG(r.rating), 4) AS avg_rating
FROM {{ ref('fact_rating') }} r
JOIN {{ ref('dim_user') }} u ON u.user_id = r.user_id
GROUP BY u.education_id, u.education
