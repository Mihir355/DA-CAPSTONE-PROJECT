with orders as (
    select *
    from {{ ref('stg_orders') }}
),

customer_metrics as (
    select
        customer_id,
        customer_segment,
        region,

        count(distinct order_id) as total_orders,

        count(distinct case
            when is_completed then order_id
        end) as completed_orders,

        round(
            sum(case
                when is_completed then order_value
                else 0
            end), 2
        ) as total_spend,

        round(
            avg(case
                when is_completed then order_value
            end), 2
        ) as avg_completed_order_value,

        min(order_date) as first_order_date,
        max(order_date) as last_order_date

    from orders
    group by
        customer_id,
        customer_segment,
        region
)

select *
from customer_metrics