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

_To be completed._

## Team

| Member | Role |
|---|---|
| Loïc | Owner & Lead |
| Aurélien | Steward |
| Robin | Custodian |
| Benjamin | Quality & Privacy |
