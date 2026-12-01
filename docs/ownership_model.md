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

## Criticality tiers

Each model has a tier, recorded in `meta.tier`. The tier says how much a failure would hurt and therefore how strict we are with it.

| Tier | Definition | What it requires |
|---|---|---|
| 1 | Feeds an executive dashboard (revenue, payments, orders) | Description required, tests with `error` severity are mandatory, a broken model is fixed within 24 hours |
| 2 | Feeds a dashboard | Description required, tests on keys (`unique`, `not_null`), a broken model is fixed within 3 days |
| 3 | Everything else | Description required only |

Tier per model:

| Model | Domain | Tier |
|---|---|---|
| `stg_orders` | sales | 1 |
| `stg_payments` | finance | 1 |
| `fct_orders` | sales | 1 |
| `fct_payments` | finance | 1 |
| `fct_revenue` | finance | 1 |
| `stg_customers` | customer | 2 |
| `stg_order_items` | sales | 2 |
| `stg_support_tickets` | support | 2 |
| `dim_customers` | customer | 2 |
| `fct_support_tickets` | support | 2 |
| `stg_products` | product | 3 |
| `stg_marketing_campaign_export` | marketing | 3 |
| `dim_products` | product | 3 |
