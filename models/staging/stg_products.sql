select
    cast(product_id as integer) as product_id,
    cast(sku as varchar) as sku,
    cast(product_name as varchar) as product_name,
    lower(trim(category)) as category,
    cast(unit_price_eur as decimal(10, 2)) as unit_price_eur,
    cast(supplier as varchar) as supplier,
    case
        when upper(trim(is_active)) = 'Y' then true
        when upper(trim(is_active)) = 'N' then false
        else null
    end as is_active
from {{ ref('products') }}
