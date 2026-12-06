SELECT p.product_id AS product_key, p.product_id, p.product_name, p.unit, p.unit_price,
       c.category_key, s.supplier_key
FROM {{ ref('stg_products') }} p
JOIN {{ ref('sdim_category') }} c ON c.category_id = p.category_id
JOIN {{ ref('sdim_supplier') }} s ON s.supplier_id = p.supplier_id
