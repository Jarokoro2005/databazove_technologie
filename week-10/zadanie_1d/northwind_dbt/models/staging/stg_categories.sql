SELECT TRIM(categoryid)::INT AS category_id,
       TRIM(categoryname) AS category_name,
       TRIM(description) AS category_description
FROM {{ source('bronze', 'categories') }}
