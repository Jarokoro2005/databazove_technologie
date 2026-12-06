SELECT TRIM(occupation_id)::INT AS occupation_id,
       COALESCE(NULLIF(TRIM(occupation_name), ''), 'unknown') AS occupation_name
FROM {{ source('bronze', 'occupations') }}
