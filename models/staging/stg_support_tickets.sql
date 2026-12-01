select
    cast(ticket_id as integer) as ticket_id,
    cast(customer_id as integer) as customer_id,
    cast(created_at as timestamp) as created_at,
    cast(channel as varchar) as channel,
    cast(subject as varchar) as subject,
    cast(message as varchar) as message,
    cast(agent_notes as varchar) as agent_notes
from {{ ref('support_tickets') }}
