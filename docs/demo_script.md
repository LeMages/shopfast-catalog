# Demo script (6 minutes)

We show the three success criteria live: S1 (find "net revenue" and its owner in under a minute), S2 (what breaks if `payments.amount` changes) and S3 (the CI fails on an undocumented model).

## Before the demo

Run once on the demo laptop, from the repo root, on an up-to-date `dev`:

```bash
uv sync --locked
uv run dbt seed
uv run dbt build
uv run dbt docs generate
uv run dbt docs serve      # keep it running in a separate terminal
```

Open these tabs in advance:

1. `docs/ownership_model.md` and `docs/raci.md` on GitHub
2. dbt docs at `http://localhost:8080`
3. The GitHub repo, **Pull requests** and **Actions** tabs
4. The screenshot of the red CI taken during the rehearsal (plan B)

Benjamin keeps the undocumented demo model `models/marts/fct_demo_undocumented.sql` ready locally. It is not pushed before the demo.

## Timeline

| Time | Speaker | Content | Command or screen |
|---|---|---|---|
| 0:00–1:00 | Loïc | The problem, then domains, owners, tiers and RACI | `docs/ownership_model.md` |
| 1:00–2:00 | Aurélien | **S1**: a "new analyst" finds "net revenue" and its owner in under a minute | dbt docs, search "net revenue" |
| 2:00–3:00 | Robin | **S2**: what breaks if `payments.amount` changes | lineage graph + `uv run dbt ls -s payments+` |
| 3:00–4:00 | Benjamin | PII tags and tests, including the payment captured on a cancelled order | `uv run dbt build` (summary) |
| 4:00–5:15 | Benjamin + Robin | **S3**: push an undocumented model to `dev`, PR `dev` → `main`, red CI and blocked merge, then add the description and owner, green CI | GitHub Actions |
| 5:15–6:00 | Loïc | Limits and next steps | none |

## Step by step

### 0:00–1:00 — Loïc: the problem and the ownership model

- ShopFast has 7 tables and 3 dashboards, but nobody knows what each column means, who is responsible for it, or what breaks when a column changes.
- Our answer: a catalog that lives in Git (dbt) and stays up to date, because the CI rejects any model without an owner or a description.
- Screen: `docs/ownership_model.md`. Show the 6 domains, the 3 tiers and what each tier requires, then the owner (Loïc, `@LeMages`).
- Screen: `docs/raci.md`. Point out that every event has exactly one "A".

### 1:00–2:00 — Aurélien: S1, find "net revenue"

- Screen: dbt docs.
- Type `net revenue` in the search bar.
- Open the glossary term, then the column `fct_revenue.net_revenue`.
- Show the definition (net = gross − refunds, D2) and the owner in `meta`.
- Goal: under a minute, start to finish.

### 2:00–3:00 — Robin: S2, impact of a change to `payments.amount`

```bash
uv run dbt ls -s payments+
# shorter output, without the tests:
uv run dbt ls -s payments+ --resource-types seed model exposure
```

- Read the output: `payments` → `stg_payments` → `fct_payments` / `fct_revenue` → exposure `zifazo_sales_overview`.
- Screen: the lineage graph in dbt docs, starting from `payments`, showing the *Zifazo Sales Overview* dashboard at the end.

### 3:00–4:00 — Benjamin: PII tags and tests

```bash
uv run dbt build
```

- Show the summary line: the build passes, with warnings only.
- Point out the `assert_no_captured_payment_on_cancelled_order` warning: one real payment was captured on a cancelled order.
- Screen: a PII column in dbt docs (for example `dim_customers.email`) with its `pii` tag and `pii_category`.

### 4:00–5:15 — Benjamin + Robin: S3, the CI blocks an undocumented model

```bash
git switch dev
git pull --ff-only origin dev
# fct_demo_undocumented.sql: a plain select on fct_orders, declared in no .yml file
git add models/marts/fct_demo_undocumented.sql
git commit -m "feat(marts): add fct_demo_undocumented"
git push origin dev
```

- On GitHub, open a PR `dev` → `main`.
- Screen: GitHub Actions. The "Check catalog metadata" step fails and names `fct_demo_undocumented` (no description, no owner). The merge button is blocked.
- Fix it: add the model to `models/marts/_marts.yml` with a `description` and `meta.owner`, then:

```bash
git add models/marts/_marts.yml
git commit -m "docs(catalog): document fct_demo_undocumented"
git push origin dev
```

- Screen: the CI runs again on the PR and turns green.

### 5:15–6:00 — Loïc: limits and next steps

- dbt docs shows lineage at model level, not column level. OpenMetadata would do it, but it needs 16 GB of RAM.
- One owner for the whole catalog is enough for a team of 4. At a larger scale we would have one owner per domain.
- Duplicate customers are not resolved (that is subject 5).

## Plan B

If the network or GitHub does not respond during S3:

```bash
# with models/marts/fct_demo_undocumented.sql present locally
uv run dbt parse
uv run python scripts/check_catalog.py   # fails and names fct_demo_undocumented
```

Then show the screenshot of the red CI taken during the rehearsal. After adding the description and owner, run `uv run dbt parse` and the check again to show it passes.
