-- Run after importing the full CSV into staging.
-- Preserves returns, zero-priced rows, and rows without customer IDs.
-- Repeatable: replaces model rows, not staging data.

BEGIN;

TRUNCATE TABLE public.fact_sales, public.dim_customers, public.dim_products;

-- Customer country is a primary-country proxy: most frequent transaction country,
-- alphabetical tie-break. Use staging country for transaction-level country analysis.
WITH customer_country_counts AS (
    SELECT
        customer_id::INTEGER AS customer_id,
        country,
        COUNT(*) AS transaction_rows
    FROM public.staging_online_retail
    WHERE customer_id IS NOT NULL
    GROUP BY customer_id::INTEGER, country
),
ranked_countries AS (
    SELECT
        customer_id,
        country,
        ROW_NUMBER() OVER (
            PARTITION BY customer_id
            ORDER BY transaction_rows DESC, country ASC NULLS LAST
        ) AS country_rank
    FROM customer_country_counts
)
INSERT INTO public.dim_customers (customer_id, country)
SELECT customer_id, country
FROM ranked_countries
WHERE country_rank = 1;

INSERT INTO public.dim_products (stock_code, description)
SELECT DISTINCT stock_code, description
FROM public.staging_online_retail
WHERE stock_code IS NOT NULL;

INSERT INTO public.fact_sales (
    invoice_no, stock_code, customer_id, quantity, unit_price, invoice_date
)
SELECT
    invoice_no, stock_code, customer_id::INTEGER, quantity, unit_price, invoice_date
FROM public.staging_online_retail;

SELECT
    (SELECT COUNT(*) FROM public.staging_online_retail) AS staging_rows,
    (SELECT COUNT(DISTINCT row_id) FROM public.staging_online_retail) AS distinct_source_ids,
    (SELECT COUNT(*) FROM public.fact_sales) AS fact_rows,
    (SELECT COUNT(*) FROM public.dim_customers) AS customer_dimension_rows,
    (SELECT COUNT(*) FROM public.dim_products) AS product_dimension_rows,
    (SELECT ROUND(SUM(quantity::NUMERIC * unit_price), 2)
     FROM public.fact_sales) AS fact_revenue;

COMMIT;
