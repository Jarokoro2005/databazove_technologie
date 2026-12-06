{{ config(indexes=[
    {'columns': ['rating_id'], 'unique': true},
    {'columns': ['user_id']}, {'columns': ['isbn']},
    {'columns': ['date_id']}, {'columns': ['time_id']}
]) }}
SELECT r.rating_id, u.user_id, b.isbn, d.date_id, t.time_id,
       r.rating, 1::INT AS rating_count,
       ROUND(r.rating / 5.0 * 100, 2)::NUMERIC(5, 2) AS rating_percentage
FROM {{ ref('stg_ratings') }} r
JOIN {{ ref('dim_user') }} u ON u.user_id = r.user_id
JOIN {{ ref('dim_book') }} b ON b.isbn = r.isbn
JOIN {{ ref('dim_date') }} d ON d.date_id = TO_CHAR(r.rated_at, 'YYYYMMDD')::INT
JOIN {{ ref('dim_time') }} t ON t.time_id = TO_CHAR(r.rated_at, 'HH24MISS')::INT
