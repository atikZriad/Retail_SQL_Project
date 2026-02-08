CREATE TABLE staging_online_retail (
    row_id INT,                     
    invoice_no VARCHAR(20),
    stock_code VARCHAR(20),
    description TEXT,
    quantity INT,
    invoice_date TIMESTAMP,
    unit_price NUMERIC(10,2),
    customer_id NUMERIC,           
    country VARCHAR(50)
);


-- Data quality filters to remove returns, zero-priced items, and records without customer identifiers.
DELETE FROM public.staging_online_retail
WHERE quantity <= 0
   OR unit_price <= 0
   OR customer_id IS NULL;


SELECT COUNT(*) FROM public.staging_online_retail;

-- copying data into tables
INSERT INTO public.fact_sales (
    invoice_no,
    stock_code,
    customer_id,
    quantity,
    unit_price,
    invoice_date
)
SELECT
    invoice_no,
    stock_code,
    customer_id::INT,
    quantity,
    unit_price,
    invoice_date
FROM public.staging_online_retail;

INSERT INTO public.dim_customers
SELECT DISTINCT
    customer_id::INT,
    country
FROM public.staging_online_retail;

INSERT INTO public.dim_products
SELECT DISTINCT
    stock_code,
    description
FROM public.staging_online_retail;

SELECT * FROM public.fact_sales;
SELECT * FROM public.dim_customers;
SELECT * FROM public.dim_products;




