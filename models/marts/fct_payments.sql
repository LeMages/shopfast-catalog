with orders as (
    select distinct *
    from {{ ref('stg_orders') }}
)

select
    p.payment_id,
    p.order_id,
    o.customer_id,
    p.payment_date,
    p.method,
    p.amount_eur,
    p.currency,
    p.card_last4,
    p.status,
    o.channel,
    o.status as order_status
from {{ ref('stg_payments') }} as p
left join orders as o
    on p.order_id = o.order_id
