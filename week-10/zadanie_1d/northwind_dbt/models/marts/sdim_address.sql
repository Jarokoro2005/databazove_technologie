SELECT DISTINCT MD5(JSON_BUILD_ARRAY(address, city, postal_code, country)::TEXT) AS address_key,
       address
FROM {{ ref('stg_customers') }}
