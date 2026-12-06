SELECT TRIM(user_id)::INT AS user_id,
       NULLIF(TRIM(first_name), '') AS first_name,
       NULLIF(TRIM(last_name), '') AS last_name,
       TRIM(age)::INT AS age,
       CASE UPPER(TRIM(gender))
           WHEN 'MALE' THEN 'M' WHEN 'FEMALE' THEN 'F'
           ELSE UPPER(TRIM(gender))
       END AS gender,
       TRIM(occupation_id)::INT AS occupation_id,
       TRIM(education_id)::INT AS education_id
FROM {{ source('bronze', 'users') }}
