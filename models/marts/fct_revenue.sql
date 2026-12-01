select
    payment_date,
    channel,
    sum(amount_eur)::decimal(12, 2) as gross_revenue,
    sum(case when status = 'refunded' then amount_eur else 0 end)::decimal(12, 2) as refunds,
    (
        sum(amount_eur)
        - sum(case when status = 'refunded' then amount_eur else 0 end)
    )::decimal(12, 2) as net_revenue
from {{ ref('fct_payments') }}
group by payment_date, channel
