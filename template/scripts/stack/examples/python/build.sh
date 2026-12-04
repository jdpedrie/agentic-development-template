#!/usr/bin/env bash
# `make build`: the distribution, into ./.bin and nowhere else.
set -euo pipefail

cd "$(dirname "$0")/../.."

uv build --out-dir .bin/dist
