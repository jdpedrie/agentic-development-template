#!/usr/bin/env bash
# End-to-end test of the template: adopt it into throwaway projects and run
# what an adopter would run.
#
#   bash tests/e2e.sh
#
# It needs python3, git, make and Go (for the Go stack example and to build
# the pinned gitleaks). Set E2E_GITLEAKS to an existing gitleaks binary of
# the pinned version to skip building one.
set -uo pipefail

here=$(cd "$(dirname "$0")/.." && pwd)
tmp=$(mktemp -d)
trap 'rm -rf "${tmp}"' EXIT

failed=0
marker="TO""DO"

# pass <name> <command...>: the command must succeed.
pass() {
	name=$1
	shift

	if out=$("$@" 2>&1); then
		echo "e2e: ok   ${name}"
	else
		echo "e2e: FAIL ${name}" >&2
		printf '%s\n' "${out}" | tail -n 25 | sed 's/^/    /' >&2
		failed=1
	fi
}

# refuse <needle> <name> <command...>: the command must fail and say <needle>.
refuse() {
	needle=$1
	name=$2
	shift 2

	if out=$("$@" 2>&1); then
		echo "e2e: FAIL ${name}: succeeded, expected a failure" >&2
		failed=1
	elif ! printf '%s' "${out}" | grep -qF -- "${needle}"; then
		echo "e2e: FAIL ${name}: failed without saying '${needle}'" >&2
		printf '%s\n' "${out}" | tail -n 25 | sed 's/^/    /' >&2
		failed=1
	else
		echo "e2e: ok   ${name}"
	fi
}

commit() {
	git -C "$1" add -A
	git -C "$1" -c user.name=e2e -c user.email=e2e@example.invalid -c commit.gpgsign=false \
		commit -q --no-verify -m "$2" >/dev/null 2>&1 || true
}

# -- a new project ---------------------------------------------------------

new="${tmp}/new"
pass "adopt into a new directory" python3 "${here}/adopt.py" "${new}" --project Demo --owner "Sam Example"
cd "${new}" || exit 1
commit "${new}" "adopt the template"

refuse "unfilled placeholder" "a project that has not been written fails the docs check" make docs-check
pass "the payload does not carry the bootstrap" \
	sh -c "! test -e bootstrap && ! test -e adopt.py && ! grep -rIlE --exclude-dir=.git 'bootstrap/|adopt\.py|ws-00' ."

# Stand in for generation: write every marked passage (here, just unmark it)
# and add the first workstream.
fill="{""{FILL}""}"
grep -rlF --exclude-dir=.git "${fill}" . | while read -r f; do
	sed -i.bak "s/${fill} *//" "${f}" && rm "${f}.bak"
done
cat >docs/plan/workstreams/ws-01-first.md <<'WS'
# First: Implementation Plan (ws-01)

## Phase A

### Task 1: Describe the thing

- [ ] **Step 1:** Do it.
WS
printf '| [ws-01 First](workstreams/ws-01-first.md) | The first thing | **next** |\n' >row.tmp
sed -i.bak '/^|---|---|---|$/r row.tmp' docs/plan/README.md && rm docs/plan/README.md.bak row.tmp
printf '| [ws-01 First](ws-01-first.md) | The first thing |\n' >row.tmp
sed -i.bak '/^|---|---|$/r row.tmp' docs/plan/workstreams/README.md && rm docs/plan/workstreams/README.md.bak row.tmp
commit "${new}" "generate the project"

pass "the docs and plan contract holds once every passage is written" make docs-check
pass "the checkers' own tests pass" make test-tools
pass "no untracked work markers" make no-todo
pass "an empty coverage list passes and says so" make coverage
pass "the owner's name was filled in" grep -q "Sam Example" AGENTS.md
pass "CLAUDE.md is a symlink to AGENTS.md" test "$(readlink CLAUDE.md)" = "AGENTS.md"

refuse "stack: test is not configured" "an unwritten stack gate fails" make test
refuse "stack: lint is not configured" "so does lint" make lint
refuse "stack: lint is not configured" "and therefore ci" make ci

echo "[gone](nowhere.md)" >>docs/README.md
refuse "link target does not exist: nowhere.md" "a broken link fails the docs check" make docs-check
git checkout -q docs/README.md

echo "# Orphan" >docs/orphan.md
refuse "docs/orphan.md: not reachable from docs/README.md" "an unindexed document fails" make docs-check
rm docs/orphan.md

sed -i.bak 's/^### Task 1: Describe the thing$/### Task 1: Describe the thing — **done**/' \
	docs/plan/workstreams/ws-01-first.md
rm docs/plan/workstreams/ws-01-first.md.bak
refuse "unticked step under a task marked done" "a task marked done with open steps fails" make docs-check
git checkout -q docs/plan/workstreams/ws-01-first.md

echo "x = 1  # ${marker}: later" >stray.py
refuse "untracked work markers" "a bare work marker fails" make no-todo
rm stray.py

# -- the Go stack example --------------------------------------------------

if command -v go >/dev/null 2>&1; then
	cp scripts/stack/examples/go/*.sh scripts/stack/
	go env GOVERSION | sed 's/^go//' >.go-version
	cat >go.mod <<MOD
module example.invalid/demo

go $(cut -d. -f1,2 .go-version)
MOD
	mkdir -p lib/scope lib/other cmd/demo
	cat >lib/scope/scope.go <<'GO'
// Package scope holds the tenant predicate.
package scope

// Clause returns the predicate every tenant-owned query must carry.
func Clause(tenant string) string {
	if tenant == "" {
		return "false"
	}

	return "tenant_id = '" + tenant + "'"
}
GO
	cat >lib/scope/scope_test.go <<'GO'
package scope_test

import (
	"testing"

	"example.invalid/demo/lib/scope"
)

func TestClauseNamesTheTenant(t *testing.T) {
	if got := scope.Clause("t1"); got != "tenant_id = 't1'" {
		t.Fatalf("got %q", got)
	}
}
GO
	cat >lib/other/other.go <<'GO'
// Package other imports nothing from scope.
package other

// One returns one.
func One() int { return 1 }
GO
	cat >cmd/demo/main.go <<'GO'
// Command demo prints a predicate.
package main

import (
	"fmt"

	"example.invalid/demo/lib/scope"
)

func main() { fmt.Println(scope.Clause("t1")) }
GO
	echo "lib/scope   the tenant predicate" >>docs/guardrails/coverage-critical.txt
	echo "lib/later   not written yet" >>docs/guardrails/coverage-critical.txt

	pass "go: lint" make lint
	pass "go: test" make test
	pass "go: build lands in .bin" sh -c 'make build && test -x .bin/demo'
	refuse "lib/scope: 66.7% is below 100" "go: an uncovered branch fails the coverage gate" make coverage

	cat >>lib/scope/scope_test.go <<'GO'

func TestClauseRefusesAnEmptyTenant(t *testing.T) {
	if got := scope.Clause(""); got != "false" {
		t.Fatalf("got %q", got)
	}
}
GO
	pass "go: full coverage passes, with the unwritten entry pending" \
		sh -c 'make coverage | grep -q "1 enforced, 1 pending"'

	commit "${new}" "a go stack"
	echo "// touched" >>lib/scope/scope.go
	pass "go: test-impacted runs the touched package and its dependents, not the rest" sh -c '
		out=$(make test-impacted BASE=HEAD 2>&1) || { echo "$out"; exit 1; }
		echo "$out" | grep -q "demo/lib/scope" && ! echo "$out" | grep -q "demo/lib/other"'
	git checkout -q lib/scope/scope.go
	echo "x" >data.bin
	pass "go: an unclassifiable change runs the full suite" \
		sh -c 'make test-impacted BASE=HEAD | grep -q "running the full suite"'
	rm data.bin

	if [ -n "${E2E_GITLEAKS:-}" ]; then
		mkdir -p .bin/tools
		cp "${E2E_GITLEAKS}" .bin/tools/gitleaks
	fi

	pass "go: make ci is green end to end" make ci

	# The hooks as a real commit would run them, over every file. Skipped
	# when pre-commit is not installed; it fetches its hook environments on
	# first use.
	if command -v pre-commit >/dev/null 2>&1; then
		commit "${new}" "before the hooks"
		pass "every pre-commit hook passes on the adopted tree" pre-commit run --all-files
	else
		echo "e2e: skip the pre-commit hooks (no pre-commit on PATH)"
	fi

	# A random string in the shape of a GitHub token: nothing real, and
	# nothing in this file for a scanner to find.
	printf 'token = "ghp_%s"\n' "$(LC_ALL=C tr -dc 'A-Za-z0-9' </dev/urandom | head -c 36)" >leak.txt
	commit "${new}" "a leaked key"
	refuse "leaks found" "a committed secret fails the scan" make secrets-scan
else
	echo "e2e: skip the Go stack example (no go on PATH)"
fi

# -- an existing project ---------------------------------------------------

old="${tmp}/old"
mkdir -p "${old}"
git -C "${old}" init -q
echo "# Mine" >"${old}/AGENTS.md"
echo "all:" >"${old}/Makefile"
pass "adopt into an existing project" \
	sh -c "python3 '${here}/adopt.py' '${old}' --owner Sam | grep -q 'left 2 existing files alone'"
pass "an existing AGENTS.md is not overwritten" grep -qx "# Mine" "${old}/AGENTS.md"
pass "adopting twice changes nothing" \
	sh -c "python3 '${here}/adopt.py' '${old}' --owner Sam | grep -q 'copied 0 files'"

# -- the template itself ---------------------------------------------------

pass "no machine-specific path or source-project name in the payload" \
	sh -c "! grep -rIlE '/Users/|podapi|orature|freespoke' '${here}/template'"

if [ "${failed}" -ne 0 ]; then
	echo "e2e: FAIL" >&2
	exit 1
fi

echo "e2e: ok"
