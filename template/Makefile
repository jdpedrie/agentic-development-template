# Repository command contract.
#
# Every target here is an outbound interface: CI jobs, pre-commit hooks and
# the plans in docs/plan/ invoke them by name. AGENTS.md documents what each
# one does; this file is the single implementation. Do not add a command to a
# workflow or a document without adding it here first: `make docs-check` fails
# on a document or workflow that names a target this file does not define.

.DEFAULT_GOAL := help

BIN_DIR   := ./.bin
TOOLS_BIN := $(BIN_DIR)/tools
PYTHON    ?= python3

# The ref `make test-impacted` diffs against. Empty lets the stack script pick
# the merge-base with the main branch.
BASE ?=

# gitleaks is pinned so the pre-commit hook and CI scan with the same rule
# engine, and installed here rather than taken from PATH so the hook cannot
# silently no-op when the tool is absent. The stamp carries the version, so
# moving the pin rebuilds the tool.
GITLEAKS_VERSION ?= v8.28.0
GITLEAKS         := $(TOOLS_BIN)/gitleaks
GITLEAKS_STAMP   := $(TOOLS_BIN)/.gitleaks-$(GITLEAKS_VERSION)

$(GITLEAKS_STAMP):
	bash scripts/install-gitleaks.sh $(GITLEAKS_VERSION) $(GITLEAKS)
	touch $@

.PHONY: help setup build lint test test-impacted coverage secrets-scan no-todo docs-check test-tools ci

help: ## List available targets.
	@grep -hE '^[a-z][a-z0-9_-]*:.*?## ' $(MAKEFILE_LIST) \
		| sort \
		| awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-16s\033[0m %s\n", $$1, $$2}'

## -- toolchain -------------------------------------------------------------

setup: $(GITLEAKS_STAMP) ## Verify tool versions; install pinned tools and the pre-commit hooks.
	bash scripts/check-tools.sh
	pre-commit install --install-hooks

## -- the stack -------------------------------------------------------------
#
# These five call scripts/stack/, which binds the contract to this project's
# language. As shipped each one fails and says it is not configured
# (docs/development/README.md, "The stack scripts").

build: ## Build everything into ./.bin.
	bash scripts/stack/build.sh

lint: ## The stack's linters and formatters, in check mode.
	bash scripts/stack/lint.sh

test: ## The full unit suite.
	bash scripts/stack/test.sh

test-impacted: ## Only the tests a change is likely to affect. BASE=<ref> sets what to diff against.
	bash scripts/stack/test-impacted.sh $(BASE)

coverage: ## 100% on every entry of docs/guardrails/coverage-critical.txt.
	bash scripts/check-coverage.sh

## -- repository checks -----------------------------------------------------

secrets-scan: $(GITLEAKS_STAMP) ## gitleaks over the full history.
	$(GITLEAKS) detect --no-banner --redact --config .gitleaks.toml

no-todo: ## No untracked work markers in code.
	bash scripts/no-todo.sh

docs-check: ## Links, the docs index, the plan's status, ADRs, skills, commands.
	$(PYTHON) tools/repocheck/repocheck.py

test-tools: ## The tests of the repository's own checkers.
	$(PYTHON) tools/repocheck/repocheck_test.py
	bash scripts/no-todo_test.sh
	bash scripts/check-coverage_test.sh

## -- everything ------------------------------------------------------------

ci: lint secrets-scan no-todo test coverage test-tools docs-check ## Everything CI runs, in CI's order.
