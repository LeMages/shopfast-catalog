with orders as (
    select distinct *
    from {{ ref('stg_orders') }}
),

order_items_agg as (
    select
        order_id,
        count(*) as item_count,
        sum(quantity) as total_quantity,
        sum(quantity * unit_price_eur) as items_amount_eur
    from {{ ref('stg_order_items') }}
    group by order_id
)

select
    o.order_id,
    o.customer_id,
    o.order_date,
    o.status,
    o.channel,
    o.shipping_country,
    o.total_amount_eur,
    coalesce(i.item_count, 0) as item_count,
    coalesce(i.total_quantity, 0) as total_quantity,
    coalesce(i.items_amount_eur, 0)::decimal(10, 2) as items_amount_eur
from orders as o
left join order_items_agg as i
    on o.order_id = i.order_id
