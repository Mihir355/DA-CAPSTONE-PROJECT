with orders as (
    select * from {{ ref('stg_orders') }}
),

monthly_metrics as (
    select
        order_month,
        count(distinct order_id) as total_orders,
        count(distinct case when is_completed then order_id end) as completed_orders,
        count(distinct case when is_completed then customer_id end) as active_customers,
        round(sum(case when is_completed then order_value else 0 end), 2) as monthly_revenue,
        round(avg(case when is_completed then order_value end), 2) as average_order_value
    from orders
    group by order_month
),

with_comparison as (
    select
        *,
        lag(monthly_revenue) over (order by order_month) as prev_month_revenue
    from monthly_metrics
)

select
    order_month,
    total_orders,
    completed_orders,
    active_customers,
    monthly_revenue,
    average_order_value,
    prev_month_revenue,
    round(monthly_revenue - prev_month_revenue, 2) as revenue_change,
    round(safe_divide(monthly_revenue - prev_month_revenue, prev_month_revenue) * 100, 1) as revenue_change_pct
from with_comparison
order by order_month