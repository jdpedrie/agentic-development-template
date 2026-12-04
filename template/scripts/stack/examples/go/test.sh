#!/usr/bin/env bash
# `make test`: the full unit suite, with the race detector, uncached, in
# shuffled order so a test that depends on another's leftovers fails.
set -euo pipefail

cd "$(dirname "$0")/../.."
. scripts/stack/_toolchain.sh

go test ./... -race -count=1 -shuffle=on
