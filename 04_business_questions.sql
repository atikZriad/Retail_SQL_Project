-- 1. Monthly revenue trend and month-over-month growth
SELECT month, revenue, mom_growth_pct
FROM public.vw_monthly_revenue
ORDER BY month;

-- 2. Which identifiable customers drive most revenue?
-- Includes the customer that crosses the 80% cumulative-revenue threshold.
WITH ordered_customers AS (
    SELECT
        customer_id,
        revenue,
        cumulative_pct,
        LAG(cumulative_pct, 1, 0) OVER (
            ORDER BY revenue DESC, customer_id
        ) AS prior_cumulative_pct
    FROM public.vw_customer_pareto
)
SELECT customer_id, revenue, cumulative_pct
FROM ordered_customers
WHERE prior_cumulative_pct < 80
ORDER BY revenue DESC, customer_id;

-- 3. New versus repeat customers over time (unknown customer IDs excluded)
SELECT month, new_customers, repeat_customers
FROM public.vw_customer_type
ORDER BY month;

-- 4. Monthly AOV: net revenue per distinct invoice; includes returns/adjustments.
SELECT month, avg_order_value
FROM public.vw_aov
ORDER BY month;

-- 5. Which countries generate the most revenue? This measures revenue, not profit.
SELECT country, revenue
FROM public.vw_country_revenue
ORDER BY revenue DESC NULLS LAST;

-- 6. Product performance at stock-code level; labels may combine descriptions.
SELECT description, units_sold, revenue
FROM public.vw_top_products
ORDER BY revenue DESC
LIMIT 10;
