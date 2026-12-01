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
| `orders` (seed) | sales | 1 |
| `payments` (seed) | finance | 1 |
| `customers` (seed) | customer | 2 |
| `order_items` (seed) | sales | 2 |
| `support_tickets` (seed) | support | 2 |
| `products` (seed) | product | 3 |
| `marketing_campaign_export` (seed) | marketing | 3 |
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

## Ownership and roles

### Owner

Loïc (@LeMages), Owner & Lead, is the owner of all 6 domains. `meta.owner` is therefore the same on every seed and every model: `"Loïc (@LeMages)"`.

As the owner, Loïc:

- validates every business definition (for example net revenue or active customer) before it goes into the glossary;
- approves every pull request to `main` (enforced by `CODEOWNERS`);
- is the contact for any question about a dataset, a column or a number on a dashboard.

### Other roles

The three other roles do not own data. They act on the catalog through the RACI (see `docs/raci.md`).

| Role | Person | Responsibilities |
|---|---|---|
| Steward | Aurélien | Writes and maintains descriptions for every seed, model and column, the glossary (doc blocks) and the exposures. Makes sure a business term can be found in the docs. |
| Custodian | Robin | Builds and runs the pipeline: dbt project, seeds, staging and marts, and the CI that runs `dbt build` and publishes the docs. |
| Quality & Privacy | Benjamin | Tags personal data (`pii` tag and `meta.pii_category`), writes the data tests, and maintains `scripts/check_catalog.py`, which fails the CI when a model has no owner, no description or an untagged PII column. |
