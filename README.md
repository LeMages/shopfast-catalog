# Zifazo

Zifazo is our catalog-as-code built on the ShopFast data: every table, column, owner and business term lives in Git (dbt + DuckDB), and the CI rejects any model that has no owner or description.

## Quickstart

We use [uv](https://docs.astral.sh/uv/) to manage Python and the dependencies. [Install it](https://docs.astral.sh/uv/getting-started/installation/) (on macOS: `brew install uv`), then run from the repo root:

```bash
uv sync --locked           # creates .venv with Python 3.11 and the locked versions
uv run dbt seed            # loads the raw CSV files into DuckDB
uv run dbt build           # builds the models and runs the tests
uv run dbt docs generate   # builds the catalog
uv run dbt docs serve      # opens the catalog in the browser
```

- There is no need to activate the virtual environment: prefix commands with `uv run`.
- dbt reads the `profiles.yml` at the repo root, so `--profiles-dir` is not needed.
- Dependencies are declared in `pyproject.toml` and locked in `uv.lock`. To add or change one, use `uv add <package>==<version>` and commit both files.

On every push to `dev`/`main` (and every PR to `main`), GitHub Actions runs the same seed/build/docs steps and uploads `target/index.html`, `manifest.json` and `catalog.json` as the `dbt-docs` artifact.

To publish the docs site on GitHub Pages (deploys from `main` only): repo **Settings → Pages → Build and deployment → Source: GitHub Actions**.

## How to find a term

To open the catalog:

```bash
uv run dbt docs generate   # builds the catalog
uv run dbt docs serve      # opens it at http://localhost:8080
```

The CI publishes the same docs site from `main` (see the Quickstart section for the GitHub Pages setting), so the catalog is also available without a local setup.

To find **net revenue** and its owner in under a minute (demo step S1):

1. Open the catalog.
2. Type `net revenue` in the search bar: the glossary entry appears first (its definition lives in `models/docs/glossary.md`).
3. Open the `fct_revenue` model and click the `net_revenue` column: the description comes from the same glossary entry via a doc block, and the `owner` meta shows **Loïc (@LeMages)**.

Every glossary term is defined once in `models/docs/glossary.md` and referenced with `{{ doc('...') }}` from the model YAML, so there is a single source of truth for each definition.

## Lineage

The full lineage graph is in dbt docs: open a model page and click the graph icon, or use the bottom-left graph view. The 3 dashboards appear as `exposure` nodes at the end of each chain.

To see what is impacted by a change to `payments.amount` (demo step S2), list everything downstream of the `payments` seed:

```bash
uv run dbt ls -s payments+
```

Real output:

```text
07:36:05  Found 13 models, 7 seeds, 36 data tests, 3 exposures, 512 macros
exposure:zifazo.zifazo_sales_overview
zifazo.marts.fct_payments
zifazo.marts.fct_revenue
zifazo.staging.stg_payments
zifazo.payments
zifazo.staging.accepted_values_stg_payments_status__captured__refunded
zifazo.assert_net_revenue_matches_captured_payments
zifazo.assert_no_captured_payment_on_cancelled_order
zifazo.marts.not_null_fct_payments_payment_id
zifazo.staging.not_null_stg_payments_payment_id
zifazo.staging.relationships_stg_payments_order_id__order_id__ref_stg_orders_
zifazo.marts.unique_fct_payments_payment_id
zifazo.staging.unique_stg_payments_payment_id
```

The chain is `payments` → `stg_payments` (renamed to `amount_eur`) → `fct_payments` → `fct_revenue` (`net_revenue`) → the `Zifazo Sales Overview` exposure, plus every test that guards these models. A change to `payments.amount` therefore reaches the net revenue shown on the Zifazo Sales Overview dashboard.

## Data quality warnings

`uv run dbt build` succeeds with the warnings below. They are defects already present in the source data: we keep the rows and report them with tests set to `warn`, while tests set to `error` fail the build.

| Test | Rows reported | Why it is a warning |
|---|---|---|
| `unique` on `stg_customers.customer_id` | 8 duplicated IDs | The source repeats customer IDs; staging keeps every row. |
| `unique` on `stg_orders.order_id` | 7 duplicated IDs | The source repeats order rows; staging keeps every row. |
| `relationships` from `stg_orders.customer_id` to `stg_customers` | 14 orders | These orders reference a customer that does not exist. |
| `relationships` from `stg_order_items.product_id` to `stg_products` | 4 items | These items reference a product that does not exist. |
| `not_null` on `stg_orders.order_date` | 11 orders | The order date is blank in the source. |
| `assert_no_future_dated_orders` | 5 orders | The order date is after `as_of_date`. |
| `assert_birth_date_in_range` | 10 customers | The birth date is before 1900-01-01 (4) or after `as_of_date` (6). |
| `assert_positive_amounts_and_quantities` | 14 rows | 6 order totals and 8 item quantities are zero or negative. |
| `assert_no_captured_payment_on_cancelled_order` | 1 payment | A payment was captured on a cancelled order and needs a follow-up. |

## Team

| Member | Role |
|---|---|
| Loïc | Owner & Lead |
| Aurélien | Steward |
| Robin | Custodian |
| Benjamin | Quality & Privacy |
