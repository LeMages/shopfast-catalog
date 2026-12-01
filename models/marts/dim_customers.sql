with customers as (
    select distinct *
    from {{ ref('stg_customers') }}
),

orders as (
    select distinct *
    from {{ ref('stg_orders') }}
),

order_stats as (
    select
        customer_id,
        count(*) as order_count,
        max(order_date) as last_order_date,
        max(
            case
                when status <> 'cancelled'
                    and order_date is not null
                    and order_date > cast('{{ var("as_of_date") }}' as date) - interval 365 day
                    and order_date <= cast('{{ var("as_of_date") }}' as date)
                then 1
                else 0
            end
        ) as has_active_order
    from orders
    group by customer_id
)

select
    c.customer_id,
    c.first_name,
    c.last_name,
    c.email,
    c.phone,
    c.birth_date,
    c.address,
    c.city,
    c.postal_code,
    c.country,
    c.signup_date,
    c.marketing_consent,
    c.loyalty_tier,
    coalesce(o.order_count, 0) as order_count,
    o.last_order_date,
    coalesce(o.has_active_order = 1, false) as is_active_customer
from customers as c
left join order_stats as o
    on c.customer_id = o.customer_id
