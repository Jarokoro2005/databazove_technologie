WITH totals AS (
    SELECT 'months' AS report, SUM(rating_count) AS total FROM {{ ref('rpt_ratings_by_month') }}
    UNION ALL SELECT 'books', SUM(rating_count) FROM {{ ref('rpt_book_ratings') }}
    UNION ALL SELECT 'education', SUM(rating_count) FROM {{ ref('rpt_ratings_by_education') }}
)
SELECT report, total
FROM totals
WHERE total IS DISTINCT FROM (SELECT COUNT(*) FROM {{ ref('fact_rating') }})
