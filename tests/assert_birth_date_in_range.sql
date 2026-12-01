{{ config(severity='warn') }}

-- Birth dates must fall between 1900-01-01 and the reference date. Ten cases exist in the source data.
select
    customer_id,
    birth_date
from {{ ref('stg_customers') }}
where birth_date < date '1900-01-01'
    or birth_date > cast('{{ var("as_of_date") }}' as date)
