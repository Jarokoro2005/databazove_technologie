SELECT DISTINCT MD5(JSON_BUILD_ARRAY(city, postal_code, country)::TEXT) AS city_key,
       city, postal_code
FROM {{ ref('stg_customers') }}
