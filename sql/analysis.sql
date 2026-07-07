-- Sales trend analysis on the online_sales database (SQLite).
-- The orders table is line-item level: one row per product in an order,
-- with order_id, order_date, amount (NULL = payment pending), product_id.
--
-- Note on syntax: the task hints mention EXTRACT(MONTH FROM order_date),
-- which is PostgreSQL. SQLite's equivalent is strftime('%m', order_date).
-- Same idea, different spelling.

-- Q1: Monthly revenue and order volume - the core of the task.
-- COUNT(DISTINCT order_id) because rows are line items, not orders.
SELECT strftime('%Y', order_date)          AS year,
       strftime('%m', order_date)          AS month,
       ROUND(SUM(amount), 0)               AS revenue,
       COUNT(DISTINCT order_id)            AS order_volume
FROM orders
GROUP BY year, month
ORDER BY year, month;

-- Q2: Top 3 months by revenue.
SELECT strftime('%Y-%m', order_date)  AS month,
       ROUND(SUM(amount), 0)          AS revenue
FROM orders
GROUP BY month
ORDER BY revenue DESC
LIMIT 3;

-- Q3: Same aggregation limited to a specific period (first half of 2026).
-- Filtering on the raw date column keeps the filter index-friendly.
SELECT strftime('%Y-%m', order_date)  AS month,
       ROUND(SUM(amount), 0)          AS revenue,
       COUNT(DISTINCT order_id)       AS order_volume
FROM orders
WHERE order_date >= '2026-01-01' AND order_date < '2026-07-01'
GROUP BY month
ORDER BY month;

-- Q4: Three counts that mean three different things.
-- COUNT(*) = line items, COUNT(DISTINCT order_id) = real orders,
-- COUNT(amount) = rows where amount is not NULL.
SELECT COUNT(*)                   AS line_items,
       COUNT(DISTINCT order_id)   AS orders,
       COUNT(amount)              AS non_null_amounts
FROM orders;

-- Q5: How aggregates treat NULLs. SUM and AVG skip them silently;
-- COALESCE makes the choice explicit when NULL should mean zero.
SELECT COUNT(*) - COUNT(amount)                  AS null_amounts,
       ROUND(SUM(amount), 0)                     AS sum_ignores_nulls,
       ROUND(AVG(amount), 2)                     AS avg_ignores_nulls,
       ROUND(AVG(COALESCE(amount, 0)), 2)        AS avg_if_nulls_were_zero
FROM orders;

-- Q6: Average order value per year, from a subquery of yearly totals.
SELECT year, ROUND(revenue / order_count, 0) AS avg_order_value
FROM (
    SELECT strftime('%Y', order_date)  AS year,
           SUM(amount)                 AS revenue,
           COUNT(DISTINCT order_id)    AS order_count
    FROM orders
    GROUP BY year
)
ORDER BY year;
