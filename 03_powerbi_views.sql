

--Monthly Revenue + MoM Growth
CREATE OR REPLACE VIEW vw_monthly_revenue AS
WITH monthly_revenue AS (
    SELECT
        DATE_TRUNC('month', invoice_date) AS month,
        SUM(quantity * unit_price) AS revenue
    FROM fact_sales
    GROUP BY 1
)
SELECT
    month,
    revenue,
    ROUND(
        (revenue - LAG(revenue) OVER (ORDER BY month)) 
        / LAG(revenue) OVER (ORDER BY month) * 100, 2
    ) AS mom_growth_pct
FROM monthly_revenue;


--Customer Revenue Contribution (Pareto)
CREATE OR REPLACE VIEW vw_customer_pareto AS
WITH customer_revenue AS (
    SELECT 
        customer_id,
        SUM(quantity * unit_price) AS revenue
    FROM fact_sales
    GROUP BY customer_id
), ranked_customers AS (
    SELECT
        customer_id,
        revenue,
        SUM(revenue) OVER () AS total_revenue,
        SUM(revenue) OVER (ORDER BY revenue DESC) AS cumulative_revenue
    FROM customer_revenue
)
SELECT
    customer_id,
    revenue,
    ROUND(cumulative_revenue / total_revenue * 100, 2) AS cumulative_pct
FROM ranked_customers;

--New vs Repeat Customers
CREATE OR REPLACE VIEW vw_customer_type AS
WITH first_purchase AS (
    SELECT
        customer_id,
        MIN(invoice_date) AS first_purchase_date
    FROM fact_sales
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
FROM fact_sales f
JOIN first_purchase fp ON f.customer_id = fp.customer_id
GROUP BY 1;

--AOV
CREATE OR REPLACE VIEW vw_aov AS
SELECT
    DATE_TRUNC('month', invoice_date) AS month,
    ROUND(SUM(quantity * unit_price) / COUNT(DISTINCT invoice_no), 2) AS avg_order_value
FROM fact_sales
GROUP BY 1;

--Revenue by Country
CREATE OR REPLACE VIEW vw_country_revenue AS
SELECT
    c.country,
    ROUND(SUM(f.quantity * f.unit_price), 2) AS revenue
FROM fact_sales f
JOIN dim_customers c ON f.customer_id = c.customer_id
GROUP BY c.country;

--Top Products
CREATE OR REPLACE VIEW vw_top_products AS
SELECT
    p.description,
    SUM(f.quantity) AS units_sold,
    ROUND(SUM(f.quantity * f.unit_price), 2) AS revenue
FROM fact_sales f
JOIN dim_products p ON f.stock_code = p.stock_code
GROUP BY p.description;




