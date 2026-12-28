-- Day 03: CTEs (MySQL 8+)
-- Sample schema: customers(id, name, city), orders(id, customer_id, order_date, amount),
-- products(id, name, category, price), order_items(order_id, product_id, qty)
-- A CTE (WITH ...) names a temporary result set so a query reads top-to-bottom,
-- like steps in a report. Interviewers love them for multi-step business questions.

-- Q1. Customers whose total spend is above the average customer spend
-- Step 1: total spend per customer. Step 2: compare each total to the overall average.
WITH customer_spend AS (
  SELECT customer_id, SUM(amount) AS total_spend
  FROM orders
  GROUP BY customer_id
)
SELECT customer_id, total_spend
FROM customer_spend
WHERE total_spend > (SELECT AVG(total_spend) FROM customer_spend)
ORDER BY total_spend DESC;

-- Q2. Top product category in each city (by revenue)
-- Step 1: revenue per city + category. Step 2: keep only the best category per city.
WITH city_category AS (
  SELECT c.city,
         p.category,
         SUM(oi.qty * p.price) AS revenue,
         RANK() OVER (PARTITION BY c.city ORDER BY SUM(oi.qty * p.price) DESC) AS rnk
  FROM customers c
  JOIN orders o       ON o.customer_id = c.id
  JOIN order_items oi ON oi.order_id = o.id
  JOIN products p     ON p.id = oi.product_id
  GROUP BY c.city, p.category
)
SELECT city, category, revenue
FROM city_category
WHERE rnk = 1
ORDER BY revenue DESC;

-- Q3. Repeat vs one-time customers: how many of each, and their revenue share
-- Step 1: orders per customer. Step 2: label and summarise.
WITH per_customer AS (
  SELECT customer_id, COUNT(*) AS order_count, SUM(amount) AS revenue
  FROM orders
  GROUP BY customer_id
),
labelled AS (
  SELECT CASE WHEN order_count >= 2 THEN 'Repeat' ELSE 'One-time' END AS segment,
         revenue
  FROM per_customer
)
SELECT segment,
       COUNT(*) AS customers,
       SUM(revenue) AS revenue,
       ROUND(SUM(revenue) * 100.0 / SUM(SUM(revenue)) OVER (), 2) AS revenue_share_pct
FROM labelled
GROUP BY segment;

-- Q4. Months where revenue beat the previous month (growth streak check)
-- Step 1: monthly revenue. Step 2: compare with the month before using LAG.
WITH monthly AS (
  SELECT DATE_FORMAT(order_date, '%Y-%m') AS month,
         SUM(amount) AS revenue
  FROM orders
  GROUP BY month
),
with_prev AS (
  SELECT month, revenue,
         LAG(revenue) OVER (ORDER BY month) AS prev_revenue
  FROM monthly
)
SELECT month, revenue, prev_revenue,
       ROUND((revenue - prev_revenue) * 100.0 / prev_revenue, 2) AS growth_pct
FROM with_prev
WHERE revenue > prev_revenue
ORDER BY month;

-- Q5. Second-highest order amount per customer (classic interview question)
-- Step 1: rank each customer's orders. Step 2: keep rank 2.
-- Note: DENSE_RANK so tied amounts share a rank instead of skipping one.
WITH ranked AS (
  SELECT customer_id, id AS order_id, amount,
         DENSE_RANK() OVER (PARTITION BY customer_id ORDER BY amount DESC) AS rnk
  FROM orders
)
SELECT customer_id, order_id, amount AS second_highest_amount
FROM ranked
WHERE rnk = 2
ORDER BY customer_id;
