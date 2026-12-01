# Zifazo

Zifazo is our catalog-as-code built on the ShopFast data: every table, column, owner and business term lives in Git (dbt + DuckDB), and the CI rejects any model that has no owner or description.

## Quickstart

Requires Python 3.11. The DuckDB profile lives at the repo root (`profiles.yml`); pass `--profiles-dir .` to every dbt command.

```bash
python3.11 -m venv .venv
source .venv/bin/activate          # Windows: .venv\Scripts\Activate.ps1
pip install -r requirements.txt
dbt seed --profiles-dir .
dbt build --profiles-dir .
dbt docs generate --profiles-dir .
dbt docs serve --profiles-dir .
```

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
