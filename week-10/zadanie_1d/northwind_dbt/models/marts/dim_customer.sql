SELECT c.customer_id AS customer_key, c.customer_id, c.customer_name, c.contact_name,
       a.address_key, ci.city_key, co.country_key
FROM {{ ref('stg_customers') }} c
JOIN {{ ref('sdim_address') }} a
  ON a.address_key = MD5(JSON_BUILD_ARRAY(c.address, c.city, c.postal_code, c.country)::TEXT)
JOIN {{ ref('sdim_city') }} ci
  ON ci.city_key = MD5(JSON_BUILD_ARRAY(c.city, c.postal_code, c.country)::TEXT)
JOIN {{ ref('sdim_country') }} co ON co.country_key = MD5(c.country)
