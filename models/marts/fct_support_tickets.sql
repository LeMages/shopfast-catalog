select
    ticket_id,
    customer_id,
    created_at,
    channel,
    subject,
    message,
    agent_notes
from {{ ref('stg_support_tickets') }}
