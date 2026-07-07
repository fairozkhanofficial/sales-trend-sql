# Sales Trend Analysis with SQL Aggregations

Monthly revenue and order volume analysis on an online sales table, done in SQLite and
presented in a notebook so every query shows its result table right below it.

## What I did

The orders table is line-item level (one row per product in an order) with
`order_id, order_date, amount, product_id` - the shape the task describes. I generated
two years of data (Jul 2024 - Jun 2026) inside the notebook with a fixed seed, and gave
it two honest patterns to find: slow overall growth, and a festive-season bump in
November-December. About 1% of amounts are NULL (pending payments) so the NULL-handling
queries have something real to handle.

Then the SQL: monthly revenue and order volume with `strftime` + GROUP BY, top 3 months
with ORDER BY + LIMIT, a date-range filter for a specific period, the three-way
difference between COUNT(*), COUNT(DISTINCT order_id) and COUNT(amount), how SUM/AVG
treat NULLs, and average order value per year from a subquery.

## What came out

![Monthly revenue](images/monthly_revenue.png)

1. Revenue and order volume grew steadily across both years, while average order value
   stayed flat - so growth comes from more orders, not bigger baskets.
2. November and December spike about 60% in both years. The top two revenue months
   overall are Nov-Dec 2025.
3. Third place, though, is plain April 2026 - ordinary months have grown to where last
   year's festive peaks were.
4. Counting the wrong thing is easy: COUNT(*) counts line items and overstates order
   volume by about 2x here. COUNT(DISTINCT order_id) counts orders.

## Files

```
notebook/sales_trends.ipynb        the analysis, queries and results together
notebook/online_sales.db          the SQLite database (rebuilt by the notebook)
sql/analysis.sql                   the queries as a standalone script
outputs/monthly_revenue_volume.csv the main results table
images/monthly_revenue.png         the trend chart
```

## How to run

```
pip install pandas matplotlib jupyter
jupyter notebook notebook/sales_trends.ipynb   # run all cells
```

The notebook rebuilds the database from scratch every run (seeded), so results are
identical on any machine. The .sql script can also be run directly against the db
with the sqlite3 command line or DB Browser for SQLite.

One syntax note: the task hints suggest `EXTRACT(MONTH FROM order_date)`, which is
PostgreSQL. SQLite does the same with `strftime('%m', order_date)` - noted in the
script where it applies.
