SELECT rating_id,
       UPPER(TRIM(isbn)) AS isbn,
       TRIM(user_id)::INT AS user_id,
       TRIM(rating)::NUMERIC(4, 2) AS rating,
       TRIM(rated_at)::TIMESTAMP AS rated_at
FROM {{ source('bronze', 'ratings') }}
