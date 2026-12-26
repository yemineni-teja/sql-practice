-- Day 01: Joins & Aggregation (MySQL)
-- Sample schema: customers(id, name, city), orders(id, customer_id, order_date, amount), products(id, name, category, price), order_items(order_id, product_id, qty)

-- Q1. Total revenue per city, highest first
SELECT c.city, SUM(o.amount) AS total_revenue
FROM customers c
JOIN orders o ON o.customer_id = c.id
GROUP BY c.city
ORDER BY total_revenue DESC;

-- Q2. Customers who never placed an order
SELECT c.id, c.name
FROM customers c
LEFT JOIN orders o ON o.customer_id = c.id
WHERE o.id IS NULL;

-- Q3. Top 5 products by quantity sold
SELECT p.name, SUM(oi.qty) AS units_sold
FROM products p
JOIN order_items oi ON oi.product_id = p.id
GROUP BY p.name
ORDER BY units_sold DESC
LIMIT 5;

-- Q4. Monthly revenue trend
SELECT DATE_FORMAT(order_date, '%Y-%m') AS month, SUM(amount) AS revenue, COUNT(*) AS orders
FROM orders
GROUP BY month
ORDER BY month;

-- Q5. Average order value per customer (only customers with 3+ orders)
SELECT customer_id, COUNT(*) AS orders, AVG(amount) AS avg_order_value
FROM orders
GROUP BY customer_id
HAVING COUNT(*) >= 3
ORDER BY avg_order_value DESC;
