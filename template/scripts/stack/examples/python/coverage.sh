#!/usr/bin/env bash
# `make coverage`, once per entry of coverage-critical.txt: runs the unit
# tests with coverage over the entry and prints its line coverage as the last
# line. The entry is a package directory or one .py file inside one. Needs
# pytest-cov in the development dependencies.
set -euo pipefail

cd "$(dirname "$0")/../.."

entry=${1%/}

case "${entry}" in
*.py) source=$(dirname "${entry}") ;;
*) source=${entry} ;;
esac

report=$(mktemp)
trap 'rm -f "${report}"' EXIT

uv run pytest -q --cov="${source}" --cov-report="json:${report}" >&2

uv run python - "${report}" "${entry}" <<'PY'
import json
import sys

report, entry = sys.argv[1], sys.argv[2]

with open(report, encoding="utf-8") as handle:
    data = json.load(handle)

if entry.endswith(".py"):
    files = {name: body for name, body in data["files"].items() if name == entry}
else:
    files = {name: body for name, body in data["files"].items() if name.startswith(entry + "/")}

if not files:
    sys.exit("coverage: no measured file for the entry; the path is wrong or holds no code")

statements = sum(body["summary"]["num_statements"] for body in files.values())
covered = sum(body["summary"]["covered_lines"] for body in files.values())

for name, body in sorted(files.items()):
    if body["missing_lines"]:
        print(f"    not covered: {name}: lines {body['missing_lines']}")

print(f"{100 * covered / statements:.1f}" if statements else "100.0")
PY
