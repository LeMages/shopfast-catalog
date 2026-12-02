# Contributions

Who did what on Zifazo. The commit lists come from `git log origin/dev --author="<name>" --oneline`, oldest first. Pull request merge commits created by GitHub are not listed.

## Loïc — Owner & Lead

**Deliverable:** the ownership model (domains, owners, tiers) and the RACI for catalog updates, plus the decisions log, CODEOWNERS, the repo setup (`dev` and `main`, protection of `main`) and the demo script.

Files: `docs/ownership_model.md`, `docs/raci.md`, `docs/decisions.md`, `.github/CODEOWNERS`, `CONTRIBUTIONS.md`, `docs/demo_script.md`.

| Commit | Message |
|---|---|
| `e8d8707` | chore: init repo structure and README skeleton |
| `4e367aa` | docs: rename project to Zifazo |
| `026a8f5` | docs: remove surname from team table |
| `3f176d0` | fix(staging): parse dd/mm/yyyy dates in stg_customers |
| `c26651d` | docs(governance): define data domains |
| `25381a4` | docs(governance): define criticality tiers |
| `2d2c56d` | docs(governance): assign ownership and role responsibilities |
| `f978644` | docs(governance): add RACI for catalog updates |
| `0a86001` | chore(governance): add CODEOWNERS |
| `2350a3c` | docs(governance): record decisions D1-D9 |
| `caccb84` | fix(marts): deduplicate customers in dim_customers |

## Aurélien — Steward

**Deliverable:** a description for every seed, model and column, a glossary of 10 business terms as doc blocks, and the exposures for the 3 dashboards.

Files: `seeds/_seeds.yml`, `models/staging/_staging.yml`, `models/marts/_marts.yml` (descriptions), `models/docs/glossary.md`, `models/exposures.yml`.

| Commit | Message |
|---|---|
| `adecb60` | docs(catalog): document seeds |
| `83a3c7b` | docs(catalog): document staging sales and finance models |
| `9b9afdd` | docs(catalog): document staging customer, product and support models |
| `3e6d932` | docs(catalog): document marts models |
| `f92238a` | docs(glossary): add 10 business terms as doc blocks |
| `90bd2ed` | docs(glossary): link net revenue to its model and owner |
| `48342f0` | feat(catalog): add exposures for 3 dashboards |
| `b7d82ad` | docs(catalog): update dim_customers descriptions after dedupe |

## Robin — Custodian

**Deliverable:** the dbt project (seeds, staging and marts) built from the raw CSV files, and the CI job that runs `dbt build` and `dbt docs` and publishes the docs site.

Files: `dbt_project.yml`, `profiles.yml`, `seeds/`, `models/staging/*.sql`, `models/marts/*.sql`, `.github/workflows/ci.yml`, README Quickstart.

| Commit | Message |
|---|---|
| `7e11c3d` | build: init dbt project with duckdb profile and pinned requirements |
| `ce7785b` | feat(seeds): add raw CSV seeds with column types |
| `a6ae8c4` | feat(staging): add stg_orders and stg_order_items |
| `b338430` | feat(staging): add stg_payments and stg_products |
| `220d23e` | feat(staging): add stg_customers, stg_support_tickets and stg_marketing_campaign_export |
| `238de1b` | fix(staging): cast customer dates to date type |
| `bb91ae5` | feat(marts): add dim_customers and dim_products |
| `ed196b7` | feat(marts): add fct_orders, fct_payments and fct_revenue |
| `9667ee8` | ci: run dbt seed, build and docs generate on push and PR |
| `2885968` | ci: publish dbt docs site |
| `e31d701` | merge: reconcile feat/marts-ci with uv on dev |
| `dc8e10b` | fix(marts): deduplicate orders before joins |
| `c0b840e` | ci: run checks on pull requests to dev |

## Benjamin — Quality & Privacy

**Deliverable:** PII tags on every personal column, tests on keys, relationships, statuses and business rules, and the CI rule that fails when a model has no owner or description (`scripts/check_catalog.py`). Also the move to uv for reproducible installs.

Files: `pyproject.toml`, `uv.lock`, `.python-version`, PII tags and tests in the `_*.yml` files, `tests/*.sql`, `scripts/check_catalog.py`, the catalog check step in `.github/workflows/ci.yml`.

| Commit | Message |
|---|---|
| `857b8b5` | Switch project to uv (dbt gave trouble on macos with pip, uv works) |
| `770bf10` | feat(privacy): tag PII columns in customers |
| `404fe5a` | feat(privacy): tag PII in support tickets, payments and marketing export |
| `c50abe5` | test: add unique and not_null tests on keys |
| `9c2e551` | test: add relationships tests between facts and dimensions |
| `dba3a3e` | test: add accepted_values tests on statuses |
| `10a3682` | test: add singular tests on revenue, orders and birth dates |
| `3b0147f` | feat(governance): add check_catalog.py for owner, description and PII tags |
| `db03946` | ci: fail build when catalog check fails |
| `e1af1b6` | test: add key tests on marts |
