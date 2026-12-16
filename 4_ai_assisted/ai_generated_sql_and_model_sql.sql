-- Queries related to model creation 

CREATE OR REPLACE TABLE shopsmart.daily_revenue AS
SELECT
  o.order_date                                  AS day,
  ROUND(SUM(oi.quantity * oi.unit_price), 2)    AS revenue
FROM shopsmart.orders o
JOIN shopsmart.order_items oi ON o.order_id = oi.order_id
WHERE o.status = 'Completed'
GROUP BY day;

SELECT COUNT(*) AS days, ROUND(SUM(revenue), 2) AS total FROM shopsmart.daily_revenue;


CREATE OR REPLACE MODEL shopsmart.revenue_forecast
OPTIONS (
  model_type = 'ARIMA_PLUS',
  time_series_timestamp_col = 'day',
  time_series_data_col = 'revenue',
  auto_arima = TRUE,
  data_frequency = 'DAILY'
) AS
SELECT day, revenue
FROM shopsmart.daily_revenue
WHERE day <= DATE '2023-11-30';


WITH f AS (
  SELECT DATE(forecast_timestamp) AS day, forecast_value
  FROM ML.FORECAST(MODEL shopsmart.revenue_forecast,
                   STRUCT(31 AS horizon, 0.9 AS confidence_level))
)
SELECT
  ROUND(SUM(f.forecast_value))  AS forecast_total,
  ROUND(SUM(a.revenue))         AS actual_total,
  ROUND(ABS(SUM(f.forecast_value) - SUM(a.revenue)) / SUM(a.revenue) * 100, 1) AS pct_error
FROM f
JOIN shopsmart.daily_revenue a ON f.day = a.day;



SELECT DATE(forecast_timestamp) AS day, ROUND(forecast_value) AS forecast,
       ROUND(prediction_interval_lower_bound) AS lower, ROUND(prediction_interval_upper_bound) AS upper
FROM ML.FORECAST(MODEL shopsmart.revenue_forecast, STRUCT(31 AS horizon, 0.9 AS confidence_level))
ORDER BY day;


CREATE OR REPLACE MODEL shopsmart.revenue_forecast_full
OPTIONS (model_type = 'ARIMA_PLUS', time_series_timestamp_col = 'day',
         time_series_data_col = 'revenue', auto_arima = TRUE, data_frequency = 'DAILY') AS
SELECT day, revenue FROM shopsmart.daily_revenue;   -- all data through 31 Dec

SELECT ROUND(SUM(forecast_value)) AS jan_2024_forecast
FROM ML.FORECAST(MODEL shopsmart.revenue_forecast_full, STRUCT(31 AS horizon, 0.9 AS confidence_level));

---------------------------------------------------------------------------------------------------------------------------------------------
-- Complex Queries generated using ChatGPT
-- query 1 -> Time to second purchase
WITH seq AS (
  SELECT customer_id, order_date,
         ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY order_date, order_id) AS order_seq
  FROM shopsmart.orders
  WHERE status = 'Completed'
),
gaps AS (
  SELECT a.customer_id,
         DATE_DIFF(b.order_date, a.order_date, DAY) AS days_to_second
  FROM seq a
  JOIN seq b ON a.customer_id = b.customer_id
            AND a.order_seq = 1 AND b.order_seq = 2
)
SELECT COUNT(*)                                   AS customers_with_2plus,
       ROUND(AVG(days_to_second), 1)              AS avg_days,
       APPROX_QUANTILES(days_to_second, 100)[OFFSET(50)] AS median_days,
       MIN(days_to_second)                        AS min_days,
       MAX(days_to_second)                        AS max_days
FROM gaps;

-- query 2 -> Product share of category and cumulative share
WITH product_rev AS (
  SELECT p.category, p.product_name,
         SUM(oi.quantity * oi.unit_price) AS revenue
  FROM shopsmart.order_items oi
  JOIN shopsmart.orders   o ON oi.order_id = o.order_id
  JOIN shopsmart.products p ON oi.product_id = p.product_id
  WHERE o.status = 'Completed'
  GROUP BY p.category, p.product_name
)
SELECT category, product_name,
       ROUND(revenue, 2) AS revenue,
       ROUND(revenue / SUM(revenue) OVER (PARTITION BY category) * 100, 2) AS pct_of_category,
       ROUND(SUM(revenue) OVER (PARTITION BY category ORDER BY revenue DESC
                                ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW)
             / SUM(revenue) OVER (PARTITION BY category) * 100, 1) AS cumulative_pct
FROM product_rev
ORDER BY category, revenue DESC;
