SELECT
    COUNT(*) AS orders,
    COUNTIF(region IS NULL) AS null_regions,
    ROUND(SUM(IF(is_completed, order_value, 0)), 2) AS completed_revenue,
    COUNTIF(total_mismatch) AS mismatched
FROM `shopsmart-capstone-513909.shopsmart_dbt.stg_orders`;


SELECT *
FROM `shopsmart_dbt.mart_monthly_revenue`
ORDER BY order_month;


SELECT
    ROUND(SUM(monthly_revenue), 2) AS total_revenue,
    SUM(total_orders) AS total_orders
FROM `shopsmart_dbt.mart_monthly_revenue`;


SELECT
    COUNT(*) AS customers,
    ROUND(SUM(total_spend), 2) AS total_spend,
    MAX(total_spend) AS max_spend,
    COUNTIF(completed_orders >= 2) AS repeat_customers,
    COUNTIF(completed_orders = 0) AS no_completed
FROM `shopsmart_dbt.int_customer_metrics`;