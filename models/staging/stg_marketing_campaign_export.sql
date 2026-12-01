select
    cast(customer_id as integer) as customer_id,
    cast(email as varchar) as email,
    cast(first_name as varchar) as first_name,
    cast(loyalty_tier as varchar) as loyalty_tier,
    cast(campaign as varchar) as campaign
from {{ ref('marketing_campaign_export') }}
