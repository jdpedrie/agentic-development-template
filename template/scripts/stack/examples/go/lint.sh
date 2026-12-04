#!/usr/bin/env bash
# `make lint`: formatting and vet, in check mode. Changes no file.
#
# Add the project's pinned linter here (for example golangci-lint, installed
# into .bin/tools by a Makefile rule) once its configuration exists.
set -euo pipefail

cd "$(dirname "$0")/../.."
. scripts/stack/_toolchain.sh

unformatted=$(gofmt -l . 2>/dev/null | grep -v '^\.bin/' || true)

if [ -n "${unformatted}" ]; then
	echo "lint: FAIL: not gofmt-formatted:" >&2
	printf '%s\n' "${unformatted}" | sed 's/^/    /' >&2
	exit 1
fi

go vet ./...
echo "lint: ok"
