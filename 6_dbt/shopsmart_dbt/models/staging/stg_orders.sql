with orders as (
    select * from {{ source('shopsmart', 'orders') }}
),

customers as (
    select
        customer_id,
        region as customer_region,
        customer_segment
    from {{ source('shopsmart', 'customers') }}
),

item_totals as (
    select
        order_id,
        sum(quantity * unit_price) as order_value
    from {{ source('shopsmart', 'order_items') }}
    group by order_id
)

select
    o.order_id,
    o.customer_id,
    cast(o.order_date as date) as order_date,
    date_trunc(cast(o.order_date as date), month) as order_month,
    trim(o.status) as status,
    trim(o.status) = 'Completed' as is_completed,
    coalesce(o.region, c.customer_region) as region,
    c.customer_segment,
    o.payment_method,
    o.total_amount,
    i.order_value,
    abs(o.total_amount - i.order_value) > 0.05 as total_mismatch

from orders o
left join customers c
    on o.customer_id = c.customer_id
left join item_totals i
    on o.order_id = i.order_id