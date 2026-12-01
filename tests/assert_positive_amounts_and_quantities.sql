{{ config(severity='warn') }}

-- Order totals and item quantities must be strictly positive. Fourteen cases exist in the source data.
select
    'stg_orders.total_amount_eur' as checked_column,
    order_id as record_id,
    total_amount_eur as invalid_value
from {{ ref('stg_orders') }}
where total_amount_eur <= 0

union all

select
    'stg_order_items.quantity' as checked_column,
    order_item_id as record_id,
    quantity as invalid_value
from {{ ref('stg_order_items') }}
where quantity <= 0
