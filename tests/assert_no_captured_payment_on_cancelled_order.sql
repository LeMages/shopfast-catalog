{{ config(severity='warn') }}

-- Money should not be captured on a cancelled order. One case exists in the source data.
select
    payment_id,
    order_id,
    amount_eur,
    status,
    order_status
from {{ ref('fct_payments') }}
where status = 'captured'
    and order_status = 'cancelled'
