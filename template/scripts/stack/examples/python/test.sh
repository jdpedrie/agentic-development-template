#!/usr/bin/env bash
# `make test`: the full unit suite. Add pytest-randomly to the development
# dependencies so the order is shuffled and a test that depends on another's
# leftovers fails.
set -euo pipefail

cd "$(dirname "$0")/../.."

uv run pytest -q
