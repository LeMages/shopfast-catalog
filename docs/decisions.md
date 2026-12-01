# Decisions

This is our decision log. Each decision has its context, what we decided and why. Loïc, as the owner, validated all of them. A decision is only changed through a pull request that updates this file.

| # | Topic | Status |
|---|---|---|
| D1 | The 3 dashboards | Validated |
| D2 | Net revenue | Validated |
| D3 | Data domains | Validated |
| D4 | Criticality tiers | Validated |
| D5 | Language | Validated |
| D6 | Owners | Validated |
| D7 | Test severity | Validated |
| D8 | Active customer | Validated |
| D9 | Scope of the `pii` tag | Validated |

## D1: The 3 dashboards

**Context.** The brief says ShopFast has 3 dashboards but does not define them. Without them we cannot show what breaks downstream when a column changes.

**Decision.** We declare 3 dashboards as dbt exposures:

| Exposure `name` | `label` | Depends on |
|---|---|---|
| `zifazo_sales_overview` | Zifazo Sales Overview | `fct_revenue`, `fct_orders` |
| `zifazo_customer_loyalty` | Zifazo Customer & Loyalty | `dim_customers`, `fct_orders` |
| `zifazo_support_performance` | Zifazo Support Performance | `fct_support_tickets`, `dim_customers` |

**Why.** Exposures put the dashboards at the end of the lineage graph, so `dbt ls -s payments+` and the docs show which dashboard is affected by a change in a source column.

## D2: Net revenue

**Context.** "Net revenue" is the term the business asks about most, and the first version of our definition was wrong.

**Decision.**

- **gross revenue** = sum of all payments;
- **refunds** = sum of payments with status `refunded`;
- **net revenue** = gross revenue minus refunds, which is the sum of `captured` payments.

Amounts are in EUR and dated by payment date. The column is `fct_revenue.net_revenue`.

**Why.** In the ShopFast data each order has at most one payment, and a refunded payment is the original payment whose status changed to `refunded`. There is no separate refund row. The 696 `refunded` payments match exactly the 433 `cancelled` and 263 `returned` orders.

Our first version was "captured minus refunded". That is wrong with this data: a refunded payment was never counted as `captured`, so subtracting it again counts the refund twice and understates net revenue by the full refunded amount.

## D3: Data domains

**Context.** We need to group the 7 tables so that each one has a clear business area and a clear place in the docs.

**Decision.** 6 domains, recorded in `meta.domain`:

- Sales: `orders`, `order_items`
- Finance: `payments`, revenue
- Customer: `customers`
- Marketing: `marketing_campaign_export`
- Product: `products`
- Support: `support_tickets`

**Why.** The domains follow the business processes behind the data, so a new analyst can guess where a table lives. The full mapping of models to domains is in `docs/ownership_model.md`.

## D4: Criticality tiers

**Context.** Not every model deserves the same level of control. A broken revenue table is more urgent than a broken product list.

**Decision.**

- Tier 1: feeds an executive dashboard (revenue, payments, orders).
- Tier 2: feeds a dashboard.
- Tier 3: everything else.

**Why.** The tier sets how strict the tests are and how fast a failure is fixed (24 hours for Tier 1, 3 days for Tier 2). The rules per tier are in `docs/ownership_model.md`.

## D5: Language

**Context.** The team writes in French, but the catalog is meant to be read by any analyst.

**Decision.** Everything in the repo is in English: code, YAML, docs, README and commit messages.

**Why.** English is the common language of dbt, of the tools we use and of most data teams. One language also keeps the search in dbt docs simple.

## D6: Owners

**Context.** Every seed and model needs an owner, and the CI refuses a model without one. We are a team of 4 with different roles.

**Decision.** Loïc (Owner & Lead) owns all domains. `meta.owner` is the same everywhere: `"Loïc (@LeMages)"`. The other three roles act through the RACI: Aurélien (Steward) for documentation, Robin (Custodian) for the pipeline and the CI, Benjamin (Quality & Privacy) for tests and PII.

**Why.** One owner gives one clear contact for every question and one approver for every pull request to `main` (enforced by `CODEOWNERS`). Splitting ownership across 4 students would create owners without real authority over the data. See `docs/raci.md`.

## D7: Test severity

**Context.** The source data already contains defects (duplicates, orphans, odd dates). If every test failed with `error`, the build would never pass and the CI would be useless.

**Decision.** `error` for the primary keys of the marts and for the catalog rules. `warn` for defects that already exist in the source (duplicates, orphans).

**Why.** Errors block what we control and what dashboards rely on. Warnings keep the known source defects visible in every build without blocking it, and we do not fix the source data in this project.

## D8: Active customer

**Context.** "Active customer" is used in the Customer & Loyalty dashboard, and a definition based on today's date would give a different number every day.

**Decision.** An active customer has at least one non-cancelled order in the 365 days before `as_of_date`. `as_of_date` is a dbt variable set to `2026-12-01` in `dbt_project.yml`. The flag is `dim_customers.is_active_customer` (about 1,075 active customers).

**Why.** A fixed reference date makes the result reproducible: anyone who runs `dbt build` gets the same number. Cancelled orders are excluded because they do not show real activity.

## D9: Scope of the `pii` tag

**Context.** We need a clear rule for which columns get the `pii` tag, otherwise the tag would end up on almost every column and lose its meaning.

**Decision.** We tag only direct identifiers, contact details, address, birth date, financial data and free text. `customer_id` and `customers.country` are not tagged.

**Why.** `customer_id` is a pseudonymous identifier present in almost every table. It is still personal data under GDPR (pseudonymised), but its lookup table, `customers`, has all its personal columns tagged. The country alone (FR, BE, DE, ES) does not identify anyone.
