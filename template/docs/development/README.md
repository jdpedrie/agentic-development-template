# Development

How the repository's commands, checks and CI fit together.

## The Make contract

The `Makefile` is the single definition of a repository command. CI jobs,
pre-commit hooks and documents invoke targets by name and never spell a
command out themselves, so a green pipeline means `make ci` is green, and
any failure can be reproduced locally with the command the log shows.

- Do not add a command to a workflow or a document without adding a target
  first. `make docs-check` fails on a document or workflow that names a
  target the `Makefile` does not define.
- `make help` lists the targets. `make ci` is the list CI runs, in order.
- Tools the repository pins are installed into `.bin/tools` by `make setup`
  and run from there, never from `PATH`: "some version" of a linter or a
  generator is not a substitute for the pinned one.
- Build output goes to `.bin/`, which is git-ignored.

## The stack scripts

The guardrails are the same in any language; five scripts bind them to this
project's stack. Each lives in `scripts/stack/`, is called by the Make target
of the same name, and as shipped prints `stack: <name> is not configured`
and exits 1. A gate that silently passes because nothing is behind it
protects nothing, so the unwritten gate is a failing one.

| Script | Called by | Contract |
|---|---|---|
| `build.sh` | `make build` | Build everything. Output only under `.bin/`. |
| `lint.sh` | `make lint` | Run the linters and formatters in check mode. Change no file. Exit non-zero on any finding. |
| `test.sh` | `make test` | Run the full unit suite: no network, no live dependencies, shuffled order, race detection where the language has it. |
| `test-impacted.sh <base>` | `make test-impacted` | Run the tests of what changed since `<base>` and of what depends on it, plus the cross-cutting contract suites. Fall back to the full suite for a change it cannot classify. |
| `coverage.sh <entry>` | `make coverage`, once per line of `coverage-critical.txt` | Run the unit tests covering `<entry>` (a package directory or one source file) and print its line coverage as a bare number, such as `100.0`, as the last line of standard output. Exit non-zero if the tests fail. |

`scripts/stack/examples/` holds worked sets to copy from. Pin the toolchain
inside each script that runs it: a pre-commit hook runs with a scrubbed
environment and goes through neither the `Makefile` nor a shell profile.

## The checkers

| Check | Command | What it holds |
|---|---|---|
| `tools/repocheck` | `make docs-check` | Links and heading fragments, the docs index, the plan's status table and done tasks, ADR naming and numbering, decision numbers, the agent entry-point symlinks, the skills list, Make targets named in documents and workflows, pinned CI actions, unfilled placeholders |
| `scripts/no-todo.sh` | `make no-todo` | No untracked work marker in code. A marker that names a ticket or an owner in parentheses is allowed |
| `scripts/check-coverage.sh` | `make coverage` | 100% on every existing entry of `coverage-critical.txt` |
| `scripts/check-tools.sh` | `make setup` | Per-machine tools are present at their minimum versions |
| gitleaks | `make secrets-scan`, pre-commit | No secret in the tree or the history |

`make test-tools` runs the checkers' own tests. A change to a checker starts
with a test that breaks the rule and asserts on the diagnostic.

### Configuring the checker

`tools/repocheck/config.json` turns on the two checks that depend on the
layout:

```json
{
  "component_roots": ["app"],
  "package_docs": [
    {"roots": ["app", "lib"], "contains": "*.go", "ignore": "*_test.go",
     "requires": "doc.go", "exclude": ["lib/gen"]}
  ]
}
```

- `component_roots`: every directory directly under one of these must have
  `docs/<name>/README.md`.
- `package_docs`: under `roots`, any directory holding a file that matches
  `contains` (and not `ignore`) must also hold the file named in `requires`.

## Pre-commit

`.pre-commit-config.yaml` is the fast subset of `make ci`: the checks worth
paying for on every commit. Anything slower than a second or two per file
belongs in CI. Revisions are pinned; updating them is a reviewed change.
Hooks are never skipped; CI reruns each hook's check, so a skipped hook
fails there.

## CI

`.github/workflows/ci.yaml` runs `make ci` on every push and pull request.
The `status` job is the only check branch protection should require: it
depends on every other job and runs even when they fail or are skipped, so
it cannot report green because the jobs it guards never ran. Actions are
pinned to a commit.

Suites too slow for every push get a second workflow that runs daily when
the main branch has moved since its last green run, and on demand
([TDD policy](../guardrails/tdd-policy.md#ci-gates)).

## Scratch

`scratch/` is git-ignored: spikes, throwaway output, and files an agent
needs while it works. Nothing in it is part of the repository, and nothing
in the repository may depend on it.
