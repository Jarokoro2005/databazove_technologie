SELECT b.isbn, b.title, b.author, b.publisher,
       COUNT(*) AS rating_count, ROUND(AVG(r.rating), 4) AS avg_rating,
       COUNT(DISTINCT r.user_id) AS reviewer_count
FROM {{ ref('fact_rating') }} r
JOIN {{ ref('dim_book') }} b ON b.isbn = r.isbn
GROUP BY b.isbn, b.title, b.author, b.publisher
