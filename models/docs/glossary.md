{% docs net_revenue %}
Net revenue is the gross amount of all original payments minus the amount of refunded payments. With this dataset, it equals the sum of payments whose status is `captured`; a refunded payment is the original payment with an updated status, not a separate refund row.

**Formula:** gross revenue - refunds = sum of captured payments. Amounts are in EUR and grouped by payment date and channel.

**Owner:** Loïc (@LeMages)  
**Model and column:** `fct_revenue.net_revenue`
{% enddocs %}

{% docs gross_revenue %}
Gross revenue is the sum of all original payment amounts, including payments whose status is `refunded`. Amounts are in EUR and grouped by payment date and channel.

**Formula:** sum of all payment amounts.

**Owner:** Loïc (@LeMages)  
**Model and column:** `fct_revenue.gross_revenue`
{% enddocs %}

{% docs refund %}
Refunds are the original payment amounts for payments with status `refunded`; the source does not contain separate refund transactions. Amounts are in EUR and grouped by payment date and channel.

**Formula:** sum of payment amounts where status is `refunded`.

**Owner:** Loïc (@LeMages)  
**Model and column:** `fct_revenue.refunds`
{% enddocs %}

{% docs order %}
An order is a customer's purchase recorded in the orders source. Exact duplicate source rows are collapsed in the order fact table, while source defects and references to missing customers remain visible.

**Owner:** Loïc (@LeMages)  
**Model and column:** `fct_orders.order_id`
{% enddocs %}

{% docs order_status %}
Order status is the normalized lifecycle state of an order: `pending`, `shipped`, `delivered`, `cancelled`, or `returned`. Source casing and whitespace are cleaned, and `canceled` is mapped to `cancelled`.

**Owner:** Loïc (@LeMages)  
**Model and column:** `fct_orders.status`
{% enddocs %}

{% docs active_customer %}
An active customer has at least one non-cancelled order dated within the 365 days before `as_of_date` (after `as_of_date - 365 days` and on or before `as_of_date`). The fixed `as_of_date` is `2026-12-01`, making this flag reproducible.

**Owner:** Loïc (@LeMages)  
**Model and column:** `dim_customers.is_active_customer`
{% enddocs %}

{% docs loyalty_tier %}
The customer's loyalty tier copied from the source. Casing, whitespace, and spelling inconsistencies are retained; the value is not standardized in this mart.

**Owner:** Loïc (@LeMages)  
**Model and column:** `dim_customers.loyalty_tier`
{% enddocs %}

{% docs average_order_value %}
Average order value is the average source-reported total amount per order for the selected population and period. It is a derived metric, not a materialized mart column.

**Formula:** sum of `fct_orders.total_amount_eur` divided by the number of orders.

**Owner:** Loïc (@LeMages)  
**Model and column:** `fct_orders.total_amount_eur` (input measure)
{% enddocs %}

{% docs marketing_consent %}
The customer's marketing consent flag, parsed from the source's `true` or `false` text into a boolean.

**Owner:** Loïc (@LeMages)  
**Model and column:** `dim_customers.marketing_consent`
{% enddocs %}

{% docs support_ticket %}
A support ticket is one customer support record, identified by its ticket ID. Its message and agent notes are retained as unmasked free text and may contain personal or financial information.

**Owner:** Loïc (@LeMages)  
**Model and column:** `fct_support_tickets.ticket_id`
{% enddocs %}
