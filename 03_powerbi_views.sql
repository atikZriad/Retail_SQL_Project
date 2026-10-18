-- Run after 02_load_model.sql.
-- Revenue is net line revenue (quantity * unit_price); returns can be negative.

CREATE OR REPLACE VIEW public.vw_monthly_revenue AS
WITH monthly_revenue AS (
    SELECT DATE_TRUNC('month', invoice_date) AS month,
           SUM(quantity::NUMERIC * unit_price) AS revenue
    FROM public.fact_sales
    GROUP BY DATE_TRUNC('month', invoice_date)
)
SELECT
    month,
    revenue,
    ROUND(
        (revenue - LAG(revenue) OVER (ORDER BY month))
        / NULLIF(LAG(revenue) OVER (ORDER BY month), 0) * 100,
        2
    ) AS mom_growth_pct
FROM monthly_revenue;

CREATE OR REPLACE VIEW public.vw_customer_pareto AS
WITH customer_revenue AS (
    SELECT customer_id, SUM(quantity::NUMERIC * unit_price) AS revenue
    FROM public.fact_sales
    WHERE customer_id IS NOT NULL
    GROUP BY customer_id
),
ranked_customers AS (
    SELECT
        customer_id,
        revenue,
        SUM(revenue) OVER () AS total_revenue,
        SUM(revenue) OVER (
            ORDER BY revenue DESC, customer_id
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS cumulative_revenue
    FROM customer_revenue
)
SELECT
    customer_id,
    revenue,
    ROUND(cumulative_revenue / NULLIF(total_revenue, 0) * 100, 2) AS cumulative_pct
FROM ranked_customers;

CREATE OR REPLACE VIEW public.vw_customer_type AS
WITH first_purchase AS (
    SELECT customer_id, MIN(invoice_date) AS first_purchase_date
    FROM public.fact_sales
    WHERE customer_id IS NOT NULL
    GROUP BY customer_id
)
SELECT
    DATE_TRUNC('month', f.invoice_date) AS month,
    COUNT(DISTINCT CASE
        WHEN f.invoice_date = fp.first_purchase_date THEN f.customer_id
    END) AS new_customers,
    COUNT(DISTINCT CASE
        WHEN f.invoice_date > fp.first_purchase_date THEN f.customer_id
    END) AS repeat_customers
FROM public.fact_sales f
JOIN first_purchase fp ON f.customer_id = fp.customer_id
GROUP BY DATE_TRUNC('month', f.invoice_date);

CREATE OR REPLACE VIEW public.vw_aov AS
SELECT
    DATE_TRUNC('month', invoice_date) AS month,
    ROUND(
        SUM(quantity::NUMERIC * unit_price)
        / NULLIF(COUNT(DISTINCT invoice_no), 0),
        2
    ) AS avg_order_value
FROM public.fact_sales
GROUP BY DATE_TRUNC('month', invoice_date);

-- Transaction-level country, not the customer's primary-country proxy.
CREATE OR REPLACE VIEW public.vw_country_revenue AS
SELECT country, ROUND(SUM(quantity::NUMERIC * unit_price), 2) AS revenue
FROM public.staging_online_retail
GROUP BY country;

-- Aggregate by stock code before joining descriptions to prevent sales fan-out.
CREATE OR REPLACE VIEW public.vw_top_products AS
WITH sales_by_stock_code AS (
    SELECT
        stock_code,
        SUM(quantity)::BIGINT AS units_sold,
        SUM(quantity::NUMERIC * unit_price) AS revenue
    FROM public.fact_sales
    GROUP BY stock_code
),
descriptions_by_stock_code AS (
    SELECT
        stock_code,
        STRING_AGG(DISTINCT description, ' / ' ORDER BY description)
            FILTER (WHERE description IS NOT NULL) AS description
    FROM public.dim_products
    GROUP BY stock_code
)
SELECT
    COALESCE(p.description, '[No description]') AS description,
    s.units_sold,
    ROUND(s.revenue, 2) AS revenue
FROM sales_by_stock_code s
LEFT JOIN descriptions_by_stock_code p ON s.stock_code = p.stock_code;
