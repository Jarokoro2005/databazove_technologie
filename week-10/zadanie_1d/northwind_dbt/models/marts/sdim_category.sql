SELECT category_id AS category_key, category_id, category_name, category_description
FROM {{ ref('stg_categories') }}
