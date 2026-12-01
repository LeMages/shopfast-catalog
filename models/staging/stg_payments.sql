select
    cast(payment_id as integer) as payment_id,
    cast(order_id as integer) as order_id,
    cast(payment_date as date) as payment_date,
    cast(method as varchar) as method,
    cast(amount as decimal(10, 2)) as amount_eur,
    cast(currency as varchar) as currency,
    cast(card_last4 as varchar) as card_last4,
    lower(trim(status)) as status
from {{ ref('payments') }}
