#!/usr/bin/env bash
# `make lint`: ruff as linter and formatter, in check mode. Changes no file.
#
# Add the type checker here once the project has chosen one.
set -euo pipefail

cd "$(dirname "$0")/../.."

uv run ruff check .
uv run ruff format --check .
echo "lint: ok"
