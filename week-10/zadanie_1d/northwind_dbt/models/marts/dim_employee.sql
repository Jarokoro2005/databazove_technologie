SELECT employee_id AS employee_key, employee_id, first_name, last_name,
       full_name, birth_date, photo, notes
FROM {{ ref('stg_employees') }}
