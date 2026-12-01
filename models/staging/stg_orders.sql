select
    cast(order_id as integer) as order_id,
    cast(customer_id as integer) as customer_id,
    cast(order_date as date) as order_date,
    case
        when lower(trim(status)) = 'canceled' then 'cancelled'
        else lower(trim(status))
    end as status,
    cast(channel as varchar) as channel,
    upper(trim(shipping_country)) as shipping_country,
    cast(total_amount_eur as decimal(10, 2)) as total_amount_eur
from {{ ref('orders') }}
