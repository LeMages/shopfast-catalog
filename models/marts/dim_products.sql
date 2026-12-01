select
    product_id,
    sku,
    product_name,
    category,
    unit_price_eur,
    supplier,
    is_active
from {{ ref('stg_products') }}
