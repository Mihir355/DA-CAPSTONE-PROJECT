-- Q1. SELECT with WHERE and ORDER BY
-- Completed orders above 3,000, largest first.
SELECT order_id, customer_id, order_date, total_amount, region
FROM shopsmart.orders
WHERE status = 'Completed'
  AND total_amount > 3000
ORDER BY total_amount DESC
LIMIT 20;

-- Q2. Aggregations by category: SUM, AVG, COUNT
-- Which categories earn the most? Also shows units sold.
SELECT
  p.category,
  ROUND(SUM(oi.quantity * oi.unit_price), 2)  AS revenue,
  SUM(oi.quantity)                            AS units_sold,
  COUNT(*)                                    AS order_lines,
  ROUND(AVG(oi.quantity * oi.unit_price), 2)  AS avg_line_value
FROM shopsmart.order_items oi
JOIN shopsmart.products p ON oi.product_id = p.product_id
JOIN shopsmart.orders   o ON oi.order_id   = o.order_id
WHERE o.status = 'Completed'
GROUP BY p.category
ORDER BY revenue DESC;

-- Q3. GROUP BY for monthly revenue
SELECT
  DATE_TRUNC(o.order_date, MONTH)             AS month,
  COUNT(DISTINCT o.order_id)                  AS orders,
  ROUND(SUM(oi.quantity * oi.unit_price), 2)  AS revenue
FROM shopsmart.orders o
JOIN shopsmart.order_items oi ON o.order_id = oi.order_id
WHERE o.status = 'Completed'
GROUP BY month
ORDER BY month;

-- Q4. INNER JOIN: orders combined with products (3-table join)
-- Order detail for the 20 most recent orders.
SELECT
  o.order_id, o.order_date, p.product_name, p.category,
  oi.quantity, oi.unit_price,
  ROUND(oi.quantity * oi.unit_price, 2) AS line_total
FROM shopsmart.orders o
INNER JOIN shopsmart.order_items oi ON o.order_id   = oi.order_id
INNER JOIN shopsmart.products    p  ON oi.product_id = p.product_id
ORDER BY o.order_date DESC, o.order_id
LIMIT 20;

-- Q5. SUBQUERY: top customers (spending above the average customer)
WITH customer_spend AS (
  SELECT o.customer_id,
         SUM(oi.quantity * oi.unit_price) AS total_spent
  FROM shopsmart.orders o
  JOIN shopsmart.order_items oi ON o.order_id = oi.order_id
  WHERE o.status = 'Completed'
  GROUP BY o.customer_id
)
SELECT c.customer_id, c.first_name, c.last_name,
       ROUND(cs.total_spent, 2) AS total_spent
FROM customer_spend cs
JOIN shopsmart.customers c ON cs.customer_id = c.customer_id
WHERE cs.total_spent > (SELECT AVG(total_spent) FROM customer_spend)  -- the subquery
ORDER BY cs.total_spent DESC
LIMIT 10;

-- Q6. CASE statement: customer segmentation by lifetime spend
WITH customer_spend AS (
  SELECT o.customer_id, SUM(oi.quantity * oi.unit_price) AS total_spent
  FROM shopsmart.orders o
  JOIN shopsmart.order_items oi ON o.order_id = oi.order_id
  WHERE o.status = 'Completed'
  GROUP BY o.customer_id
)
SELECT
  CASE
    WHEN total_spent >= 5000 THEN 'High Value'
    WHEN total_spent >= 2000 THEN 'Mid Value'
    ELSE 'Low Value'
  END                               AS value_segment,
  COUNT(*)                          AS customers,
  ROUND(AVG(total_spent), 2)        AS avg_spent,
  ROUND(SUM(total_spent), 2)        AS segment_revenue
FROM customer_spend
GROUP BY value_segment
ORDER BY avg_spent DESC;

-- Q7. Window function ROW_NUMBER: top 3 products within each category
WITH product_rev AS (
  SELECT p.category, p.product_name,
         SUM(oi.quantity * oi.unit_price) AS revenue
  FROM shopsmart.order_items oi
  JOIN shopsmart.products p ON oi.product_id = p.product_id
  JOIN shopsmart.orders   o ON oi.order_id   = o.order_id
  WHERE o.status = 'Completed'
  GROUP BY p.category, p.product_name
),
ranked AS (
  SELECT *, ROW_NUMBER() OVER (PARTITION BY category ORDER BY revenue DESC) AS rank_in_category
  FROM product_rev
)
SELECT category, rank_in_category, product_name, ROUND(revenue, 2) AS revenue
FROM ranked
WHERE rank_in_category <= 3
ORDER BY category, rank_in_category;

-- Q8. Underperforming products: bottom 10 by revenue
SELECT p.product_name, p.category, p.price, p.profit_margin,
       SUM(oi.quantity)                           AS units_sold,
       ROUND(SUM(oi.quantity * oi.unit_price), 2) AS revenue
FROM shopsmart.products p
LEFT JOIN shopsmart.order_items oi ON p.product_id = oi.product_id
LEFT JOIN shopsmart.orders o ON oi.order_id = o.order_id AND o.status = 'Completed'
GROUP BY p.product_name, p.category, p.price, p.profit_margin
ORDER BY revenue ASC
LIMIT 10;

-- Q9. Order status and regional performance (cancellation rate)
SELECT region,
       COUNT(*)                                          AS orders,
       COUNTIF(status = 'Completed')                     AS completed,
       ROUND(SAFE_DIVIDE(COUNTIF(status != 'Completed'), COUNT(*)) * 100, 2) AS pct_not_completed
FROM shopsmart.orders
WHERE region IS NOT NULL
GROUP BY region
ORDER BY orders DESC;

-- Q10. Month-over-month growth with LAG (window function)
WITH monthly AS (
  SELECT DATE_TRUNC(o.order_date, MONTH) AS month,
         SUM(oi.quantity * oi.unit_price) AS revenue
  FROM shopsmart.orders o
  JOIN shopsmart.order_items oi ON o.order_id = oi.order_id
  WHERE o.status = 'Completed'
  GROUP BY month
)
SELECT month,
       ROUND(revenue, 2) AS revenue,
       ROUND(LAG(revenue) OVER (ORDER BY month), 2) AS prev_month,
       ROUND(SAFE_DIVIDE(revenue - LAG(revenue) OVER (ORDER BY month),
                         LAG(revenue) OVER (ORDER BY month)) * 100, 1) AS mom_growth_pct
FROM monthly
ORDER BY month;