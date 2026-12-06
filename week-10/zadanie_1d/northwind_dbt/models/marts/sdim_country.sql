SELECT DISTINCT MD5(country) AS country_key, country
FROM {{ ref('stg_customers') }}
