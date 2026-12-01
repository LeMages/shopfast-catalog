{{ config(severity='warn') }}

-- Orders cannot be dated after the reference date. Five cases exist in the source data.
select
    order_id,
    order_date
from {{ ref('stg_orders') }}
where order_date > cast('{{ var("as_of_date") }}' as date)
