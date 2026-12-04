#!/usr/bin/env bash
# `make test-impacted`: the packages a change touches and every package that
# depends on them, plus the cross-cutting contract suites.
#
# A local shortcut only. CI runs the full suite, and so does anyone about to
# merge. A change this script cannot map to packages runs everything: a gap
# in the mapping is not evidence there is nothing to test.
set -euo pipefail

cd "$(dirname "$0")/../.."
. scripts/stack/_toolchain.sh

# Packages that hold cross-cutting contracts and always run. List them here
# as they are written (the authorization map's test, the lint rules' tests).
ALWAYS=""

base=${1:-}

if [ -z "${base}" ]; then
	base=$(git merge-base HEAD origin/main 2>/dev/null ||
		git merge-base HEAD main 2>/dev/null || echo HEAD)
fi

changed=$({
	git diff --name-only "${base}"
	git ls-files --others --exclude-standard
} | sort -u)

if [ -z "${changed}" ]; then
	echo "test-impacted: nothing changed since ${base}"
	exit 0
fi

full() {
	echo "test-impacted: $1; running the full suite"
	exec go test ./... -race -count=1 -shuffle=on
}

if printf '%s\n' "${changed}" | grep -qE '^(go\.mod|go\.sum|\.go-version)$'; then
	full "the module or the toolchain changed"
fi

# Anything that is neither Go nor documentation may be read at runtime by a
# test this script knows nothing about.
other=$(printf '%s\n' "${changed}" | grep -vE '(\.go$|\.md$|^docs/|^\.agents/)' || true)

if [ -n "${other}" ]; then
	full "cannot classify $(printf '%s\n' "${other}" | head -n 1)"
fi

module=$(go list -m)
touched=$(printf '%s\n' "${changed}" | grep '\.go$' | while IFS= read -r file; do
	dir=$(dirname "${file}")

	if [ "${dir}" = "." ]; then
		echo "${module}"
	else
		echo "${module}/${dir}"
	fi
done | sort -u)

if [ -z "${touched}" ]; then
	echo "test-impacted: only documentation changed since ${base}"
	exit 0
fi

# One line per package: itself, then everything it imports, test imports
# included. A package is impacted when any word on its line was touched.
targets=$(go list -f '{{.ImportPath}} {{join .Deps " "}} {{join .TestImports " "}} {{join .XTestImports " "}}' ./... |
	awk -v touched="${touched}" '
		BEGIN { n = split(touched, list, "\n"); for (i = 1; i <= n; i++) want[list[i]] = 1 }
		{ for (i = 1; i <= NF; i++) if ($i in want) { print $1; break } }' | sort -u)

# shellcheck disable=SC2086
set -- ${targets} ${ALWAYS}

if [ "$#" -eq 0 ]; then
	full "the touched packages are not in the module's package list"
fi

echo "test-impacted: $# package(s) since ${base}"
go test "$@" -race -count=1 -shuffle=on
