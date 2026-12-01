-- Net revenue (gross revenue minus refunds) must equal the sum of captured payments.
with revenue as (
    select coalesce(sum(net_revenue), 0) as net_revenue
    from {{ ref('fct_revenue') }}
),

captured as (
    select coalesce(sum(amount_eur), 0) as captured_amount
    from {{ ref('stg_payments') }}
    where status = 'captured'
)

select
    revenue.net_revenue,
    captured.captured_amount
from revenue
cross join captured
where revenue.net_revenue <> captured.captured_amount
