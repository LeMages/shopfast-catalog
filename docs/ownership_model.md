# Ownership model

This document describes how we organise the Zifazo catalog: which domain each table belongs to, how critical each model is, and who is responsible for it.

## Data domains

We split the ShopFast data into 6 business domains. Every seed and every model belongs to exactly one domain, recorded in `meta.domain`.

| Domain | Scope | Seeds | Staging models | Marts |
|---|---|---|---|---|
| `sales` | Orders and the items they contain | `orders`, `order_items` | `stg_orders`, `stg_order_items` | `fct_orders` |
| `finance` | Payments and revenue | `payments` | `stg_payments` | `fct_payments`, `fct_revenue` |
| `customer` | Customer profiles and activity | `customers` | `stg_customers` | `dim_customers` |
| `marketing` | Campaign targeting export | `marketing_campaign_export` | `stg_marketing_campaign_export` | none (documented as an export) |
| `product` | Product catalog | `products` | `stg_products` | `dim_products` |
| `support` | Customer support tickets | `support_tickets` | `stg_support_tickets` | `fct_support_tickets` |
