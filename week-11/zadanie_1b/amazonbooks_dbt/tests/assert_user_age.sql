SELECT user_id, age
FROM {{ ref('stg_users') }}
WHERE age IS NULL OR age < 0 OR age > 120
