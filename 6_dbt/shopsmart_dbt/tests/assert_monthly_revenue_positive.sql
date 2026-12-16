select
    order_month,
    monthly_revenue
from {{ ref('mart_monthly_revenue') }}
where monthly_revenue <= 0