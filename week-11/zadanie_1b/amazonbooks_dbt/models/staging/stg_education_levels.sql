SELECT TRIM(education_id)::INT AS education_id,
       COALESCE(NULLIF(TRIM(education_name), ''), 'unknown') AS education_name
FROM {{ source('bronze', 'education_levels') }}
