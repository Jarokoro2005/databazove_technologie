-- Dataset ma najviac 3 hodnotenia jednej knihy; preto minimalne 2, nie 100.
SELECT isbn, title, author, rating_count, ROUND(avg_rating, 2) AS avg_rating
FROM {{ ref('rpt_book_ratings') }}
WHERE rating_count >= 2
ORDER BY avg_rating DESC, rating_count DESC, isbn
LIMIT 10
