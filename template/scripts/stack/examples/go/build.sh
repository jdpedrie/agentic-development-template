#!/usr/bin/env bash
# `make build`: every main package, into ./.bin and nowhere else.
set -euo pipefail

cd "$(dirname "$0")/../.."
. scripts/stack/_toolchain.sh

mkdir -p .bin
go build -o ./.bin/ ./...
