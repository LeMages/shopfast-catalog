"""Fail when a model or seed of the catalog breaks our governance rules.

Reads target/manifest.json (run `uv run dbt parse` or `uv run dbt build` first)
and checks that every model and seed of the project has:
  - a description;
  - an owner (meta.owner);
  - the `pii` tag on every declared column whose name is a known personal data name.

Exit code 0 when everything passes, 1 otherwise.
"""

import json
import sys
from pathlib import Path

MANIFEST_PATH = Path(__file__).resolve().parent.parent / "target" / "manifest.json"

CHECKED_RESOURCE_TYPES = ("model", "seed")

PII_COLUMN_NAMES = {
    "email",
    "phone",
    "first_name",
    "last_name",
    "birth_date",
    "address",
    "postal_code",
    "card_last4",
    "message",
    "agent_notes",
}

PII_TAG = "pii"


def is_blank(value):
    return value is None or not str(value).strip()


def check_node(node):
    """Return one message per rule broken by a model or a seed."""
    label = f"{node['resource_type']} '{node['name']}' ({node['original_file_path']})"
    problems = []

    if is_blank(node.get("description")):
        problems.append(f"{label}: missing description")

    meta = {**node.get("config", {}).get("meta", {}), **node.get("meta", {})}
    if is_blank(meta.get("owner")):
        problems.append(f"{label}: missing meta.owner")

    for column in node.get("columns", {}).values():
        name = column["name"]
        if name.lower() in PII_COLUMN_NAMES and PII_TAG not in column.get("tags", []):
            problems.append(f"{label}: column '{name}' is personal data but has no '{PII_TAG}' tag")

    return problems


def main():
    if not MANIFEST_PATH.is_file():
        print(f"Catalog check failed: {MANIFEST_PATH} not found. Run `uv run dbt parse` first.")
        return 1

    manifest = json.loads(MANIFEST_PATH.read_text(encoding="utf-8"))
    project = manifest["metadata"]["project_name"]
    nodes = sorted(
        (
            node
            for node in manifest["nodes"].values()
            if node["package_name"] == project and node["resource_type"] in CHECKED_RESOURCE_TYPES
        ),
        key=lambda node: (node["resource_type"], node["name"]),
    )

    if not nodes:
        print("Catalog check failed: no model or seed found in the manifest.")
        return 1

    problems = [problem for node in nodes for problem in check_node(node)]

    if problems:
        print(f"Catalog check failed with {len(problems)} problem(s):")
        for problem in problems:
            print(f"  - {problem}")
        return 1

    models = sum(node["resource_type"] == "model" for node in nodes)
    seeds = len(nodes) - models
    print(f"Catalog check passed: {models} models and {seeds} seeds checked.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
