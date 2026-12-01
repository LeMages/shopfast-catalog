select
    cast(customer_id as integer) as customer_id,
    cast(first_name as varchar) as first_name,
    cast(last_name as varchar) as last_name,
    cast(email as varchar) as email,
    cast(phone as varchar) as phone,
    cast(coalesce(
        try_cast(birth_date as date),
        try_strptime(birth_date, '%m-%d-%Y'),
        try_strptime(birth_date, '%d-%m-%Y'),
        try_strptime(birth_date, '%d/%m/%Y')
    ) as date) as birth_date,
    cast(address as varchar) as address,
    cast(city as varchar) as city,
    cast(postal_code as varchar) as postal_code,
    case
        when upper(trim(country)) in ('FR', 'FRA', 'FRANCE') then 'FR'
        when lower(trim(country)) in ('france', 'fr') then 'FR'
        when upper(trim(country)) in ('DE', 'DEU', 'GERMANY', 'ALLEMAGNE') then 'DE'
        when lower(trim(country)) in ('germany', 'allemagne', 'de') then 'DE'
        when upper(trim(country)) in ('BE', 'BEL', 'BELGIUM', 'BELGIQUE') then 'BE'
        when lower(trim(country)) in ('belgium', 'belgique', 'be') then 'BE'
        when upper(trim(country)) in ('ES', 'ESP', 'SPAIN', 'ESPAGNE') then 'ES'
        when lower(trim(country)) in ('spain', 'espagne', 'es') then 'ES'
        when trim(country) = '' or country is null then null
        else upper(trim(country))
    end as country,
    cast(coalesce(
        try_cast(signup_date as date),
        try_strptime(signup_date, '%m-%d-%Y'),
        try_strptime(signup_date, '%d-%m-%Y'),
        try_strptime(signup_date, '%d/%m/%Y')
    ) as date) as signup_date,
    cast(marketing_consent as boolean) as marketing_consent,
    cast(loyalty_tier as varchar) as loyalty_tier
from {{ ref('customers') }}
