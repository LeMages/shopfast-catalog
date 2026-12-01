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

_To be completed._

## Lineage

_To be completed._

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
