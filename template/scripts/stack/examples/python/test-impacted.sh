#!/usr/bin/env bash
# `make test-impacted`: Python has no cheap, exact import graph, so this runs
# the full suite unless only documentation changed. Replace it with a mapping
# when the suite is slow enough to be worth one; until then the honest answer
# to "what could this change break" is "anything".
set -euo pipefail

cd "$(dirname "$0")/../.."

base=${1:-}

if [ -z "${base}" ]; then
	base=$(git merge-base HEAD origin/main 2>/dev/null ||
		git merge-base HEAD main 2>/dev/null || echo HEAD)
fi

changed=$({
	git diff --name-only "${base}"
	git ls-files --others --exclude-standard
} | sort -u | grep -vE '(\.md$|^docs/|^\.agents/)' || true)

if [ -z "${changed}" ]; then
	echo "test-impacted: only documentation changed since ${base}"
	exit 0
fi

exec bash scripts/stack/test.sh
