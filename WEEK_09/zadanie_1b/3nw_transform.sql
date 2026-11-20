DROP TABLE IF EXISTS gold.fact_sales CASCADE;
DROP TABLE IF EXISTS gold.dim_date CASCADE;
DROP TABLE IF EXISTS gold.dim_customer CASCADE;
DROP TABLE IF EXISTS gold.dim_employee CASCADE;
DROP TABLE IF EXISTS gold.dim_product CASCADE;
DROP TABLE IF EXISTS gold.dim_shipper CASCADE;

CREATE TABLE gold.dim_customer (
    customer_key    SERIAL PRIMARY KEY,
    customer_id     INT NOT NULL UNIQUE,
    customer_name   VARCHAR(100),
    contact_name    VARCHAR(100),
    address         VARCHAR(150),
    city            VARCHAR(50),
    postal_code     VARCHAR(20),
    country         VARCHAR(50)
);

CREATE TABLE gold.dim_employee (
    employee_key    SERIAL PRIMARY KEY,
    employee_id     INT NOT NULL UNIQUE,
    first_name      VARCHAR(50),
    last_name       VARCHAR(50),
    full_name       VARCHAR(110),
    birth_date      DATE,
    photo           VARCHAR(50),
    notes           TEXT
);

CREATE TABLE gold.dim_product (
    product_key             SERIAL PRIMARY KEY,
    product_id              INT NOT NULL UNIQUE,
    product_name            VARCHAR(100),
    unit                    VARCHAR(50),
    unit_price              NUMERIC(10, 2),
    category_id             INT,
    category_name           VARCHAR(50),
    category_description    TEXT,
    supplier_id             INT,
    supplier_name           VARCHAR(100),
    supplier_city           VARCHAR(50),
    supplier_country        VARCHAR(50)
);

CREATE TABLE gold.dim_shipper (
    shipper_key     SERIAL PRIMARY KEY,
    shipper_id      INT NOT NULL UNIQUE,
    shipper_name    VARCHAR(50),
    phone           VARCHAR(30)
);

CREATE TABLE gold.dim_date (
    date_key        INT PRIMARY KEY, -- formát YYYYMMDD
    full_date       DATE NOT NULL UNIQUE,
    year            INT,
    quarter         INT,
    month           INT,
    month_name      VARCHAR(20),
    day             INT,
    day_of_week     INT,
    is_weekend      BOOLEAN
);

CREATE TABLE gold.fact_sales (
    sales_key       SERIAL PRIMARY KEY,
    order_id        INT NOT NULL,
    order_detail_id INT NOT NULL UNIQUE,
    date_key        INT REFERENCES gold.dim_date(date_key),
    customer_key    INT REFERENCES gold.dim_customer(customer_key),
    employee_key    INT REFERENCES gold.dim_employee(employee_key),
    product_key     INT REFERENCES gold.dim_product(product_key),
    shipper_key     INT REFERENCES gold.dim_shipper(shipper_key),
    quantity        INT NOT NULL,
    unit_price      NUMERIC(10, 2) NOT NULL,
    total_amount    NUMERIC(12, 2) NOT NULL
);

INSERT INTO gold.dim_customer (
    customer_id, customer_name, contact_name, address, city, postal_code, country
)
SELECT
    customer_id, customer_name, contact_name, address, city, postal_code, country
FROM silver.stg_customers;

INSERT INTO gold.dim_employee (
    employee_id, first_name, last_name, full_name, birth_date, photo, notes
)
SELECT
    employee_id, first_name, last_name, full_name, birth_date, photo, notes
FROM silver.stg_employees;

INSERT INTO gold.dim_product (
    product_id, product_name, unit, unit_price,
    category_id, category_name, category_description,
    supplier_id, supplier_name, supplier_city, supplier_country
)
SELECT
    p.product_id,
    p.product_name,
    p.unit,
    p.unit_price,
    c.category_id,
    c.category_name,
    c.category_description,
    s.supplier_id,
    s.supplier_name,
    s.city,
    s.country
FROM silver.stg_products p
LEFT JOIN silver.stg_categories c ON p.category_id = c.category_id
LEFT JOIN silver.stg_suppliers s  ON p.supplier_id = s.supplier_id;

INSERT INTO gold.dim_shipper (
    shipper_id, shipper_name, phone
)
SELECT
    shipper_id, shipper_name, phone
FROM silver.stg_shippers;

INSERT INTO gold.dim_date (
    date_key, full_date, year, quarter, month, month_name, day, day_of_week, is_weekend
)
SELECT DISTINCT
    TO_CHAR(order_date, 'YYYYMMDD')::INT AS date_key,
    order_date AS full_date,
    EXTRACT(YEAR FROM order_date)::INT AS year,
    EXTRACT(QUARTER FROM order_date)::INT AS quarter,
    EXTRACT(MONTH FROM order_date)::INT AS month,
    TRIM(TO_CHAR(order_date, 'Month')) AS month_name,
    EXTRACT(DAY FROM order_date)::INT AS day,
    EXTRACT(ISODOW FROM order_date)::INT AS day_of_week,
    CASE WHEN EXTRACT(ISODOW FROM order_date) IN (6, 7) THEN TRUE ELSE FALSE END AS is_weekend
FROM silver.stg_orders
ORDER BY full_date;

INSERT INTO gold.fact_sales (
    order_id, order_detail_id, date_key, customer_key, employee_key, product_key, shipper_key,
    quantity, unit_price, total_amount
)
SELECT
    o.order_id,
    od.order_detail_id,
    d.date_key,
    dc.customer_key,
    de.employee_key,
    dp.product_key,
    ds.shipper_key,
    od.quantity,
    od.unit_price,
    od.total_amount
FROM silver.stg_order_details od
JOIN silver.stg_orders o        ON od.order_id = o.order_id
JOIN gold.dim_date d            ON o.order_date = d.full_date
JOIN gold.dim_customer dc       ON o.customer_id = dc.customer_id
JOIN gold.dim_employee de       ON o.employee_id = de.employee_id
JOIN gold.dim_product dp        ON od.product_id = dp.product_id
JOIN gold.dim_shipper ds        ON o.shipper_id = ds.shipper_id;
