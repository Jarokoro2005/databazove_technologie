WITH monthly AS (
    SELECT d.year, d.month, COUNT(*) AS rating_count,
           ROUND(AVG(r.rating), 4) AS avg_rating,
           COUNT(DISTINCT r.user_id) AS active_users
    FROM {{ ref('fact_rating') }} r
    JOIN {{ ref('dim_date') }} d ON d.date_id = r.date_id
    GROUP BY d.year, d.month
), months AS (
    SELECT DISTINCT DATE_TRUNC('month', full_date)::DATE AS rating_month, year, month
    FROM {{ ref('dim_date') }}
)
SELECT m.rating_month, COALESCE(r.rating_count, 0) AS rating_count,
       r.avg_rating, COALESCE(r.active_users, 0) AS active_users
FROM months m
LEFT JOIN monthly r ON r.year = m.year AND r.month = m.month
