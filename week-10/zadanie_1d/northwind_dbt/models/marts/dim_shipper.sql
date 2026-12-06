SELECT shipper_id AS shipper_key, shipper_id, shipper_name, phone
FROM {{ ref('stg_shippers') }}
