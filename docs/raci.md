# RACI for catalog updates

This document says who does what when the Zifazo catalog changes. We keep it short on purpose: every event has exactly one accountable person.

- **R** (Responsible): does the work.
- **A** (Accountable): takes the final decision and answers for the result. Exactly one per row.
- **C** (Consulted): gives input before the change is merged.
- **I** (Informed): is told once the change is merged.

| Event | Owner (Loïc) | Steward (Aurélien) | Custodian (Robin) | Quality & Privacy (Benjamin) |
|---|---|---|---|---|
| New model | A | R | R | C |
| New column | A | R | R | C |
| Column renamed or removed | A | R | R | C |
| Business definition changed | A | R | I | I |
| New PII detected | C | I | C | A/R |
| New dashboard (exposure) | A | R | C | I |
| Failing CI check | I | C | A/R | R |

Notes on the table:

- For a new model or column, Robin writes the SQL and Aurélien writes the descriptions; Benjamin is consulted for tests and PII tags.
- A renamed or removed column can break a dashboard, so Aurélien checks the lineage and the exposures before the change goes in.
- Benjamin is accountable for PII and decides the `pii` tag and the `meta.pii_category`, and Loïc is consulted as the data owner.
- Robin is accountable for the CI. Benjamin fixes the failures that come from a test or from `scripts/check_catalog.py`, and Aurélien fixes missing descriptions.

## Update process

Every change to the catalog follows the same path:

1. **Branch**: the person who is Responsible creates a work branch from `dev` (`feat/...`, `docs/...`, `test/...`).
2. **Pull request to `dev`**: the change is reviewed by the people marked C on the row.
3. **CI**: GitHub Actions runs `dbt seed`, `dbt build` and `scripts/check_catalog.py`. A model without an owner, a description or a PII tag on a personal column fails the build, so it cannot be merged.
4. **Pull request to `main`**: once `dev` is green, a team member opens a pull request from `dev` to `main`. `CODEOWNERS` requests a review from the owner, and Loïc approves it. The owner never opens this pull request, because GitHub does not allow approving your own pull request.
