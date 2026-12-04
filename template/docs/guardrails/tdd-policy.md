# Test-Driven Development Policy

TDD is mandatory in this repository. This is not a preference; it is the
mechanism by which AI-written code stays honest. A test written before the
code is a specification; a test written after is a rationalization.

## The cycle

```
RED    write the smallest test that fails for the right reason
       run it; confirm it fails; confirm the failure message is the one you expect
GREEN  write the least code that makes it pass
       run it; confirm it passes; run the package's full test set
REFACTOR
       clean up with tests green; no behavior change
COMMIT one task, one commit
```

The RED step's "run it and confirm it fails" is not optional. A test that
passes before the implementation exists is testing nothing. Agents paste the
failing output into their task report.

## What "test first" means per layer

{{FILL}} The rows below are the shape; replace them with this project's layers
and tools, and add a row as each new layer appears.

| Layer | Test first means |
|---|---|
| Pure logic (math, parsing, identity, allocation) | A table-driven unit test keyed by case name. Golden vectors, checked in, for anything cryptographic or monetary; changing a golden file is a reviewed event. |
| A repository over a database | An integration test against a real database that writes through the production code path and asserts on read-back. Unit tests cover only logic that needs no database. |
| A handler or endpoint | A test through the real middleware chain. Every endpoint has a test for: unauthenticated is denied, unauthorized is denied, another tenant's data is not returned, the happy path. |
| A chokepoint (auth, scoping, quota) | A test that enumerates every path the chokepoint guards and fails when a new one is unmapped. |
| A job or workflow | A test of the orchestration with its steps faked (order, retries, what a parked failure looks like). Each step has its own tests. |
| A schema migration | Up, then down, then up against a scratch database; a schema snapshot test guards accidental drift. |
| A call to a model or a paid API | A recorded fixture. Never a live call in a unit test. |

## Exemptions (exhaustive)

1. **Generated code**: not tested directly; the generator's inputs are.
2. **Entry-point wiring** (`main`): covered by a smoke test that starts the
   binary, not by unit tests of the wiring.
3. **Spikes**: throwaway code written to answer a question. It lives on a
   branch that is never merged, or under `scratch/`, which is git-ignored.

Nothing else is exempt. "It is just a config struct" is not an exemption; a
config struct has a test that loads it from a fixture environment.

## Conventions that hold in any language

- **Time and randomness are injected.** Production code asks a clock it was
  given; tests swap it. Never sleep to wait for a condition: poll with a
  short interval and a deadline, or wait on a signal.
- **No network in unit tests.** HTTP is faked at the transport; every
  external dependency sits behind an interface with an in-memory fake.
- **Integration tests always compile and skip at runtime.** No build tag or
  separate directory that hides them from the linter and the type checker: a
  file nobody compiles is a file nobody notices break. Each one checks an
  environment variable first and skips unless it is set.
- **No shared state between tests.** A fresh database or namespace per test
  rather than truncation between them. The suite runs in shuffled order.
- **A test asserts behavior, not the implementation's incidental structure.**
- **A test that needs a repository path asks for the root**, never
  `../../..`: a relative hop encodes the package's depth, so moving the
  package breaks a test that has nothing to do with the move.

Language-specific conventions (naming, table shape, assertion library) belong
in a stack skill under `.agents/skills/`, written when the patterns settle.

## CI gates

`make ci` runs everything CI runs, in CI's order (the `ci` target in the
Makefile is the list), and fails fast:

1. `make lint`: the stack's linters and formatters
2. `make secrets-scan`: gitleaks over the full history
3. `make no-todo`: no untracked work markers
4. `make test`: the full unit suite
5. `make coverage`: 100% on the coverage-critical list
6. `make test-tools`: the repository's own checkers
7. `make docs-check`: the documentation and planning contract

A change cannot merge with a red pipeline. There is no "skip CI" label.

Suites too slow for every push (integration against real dependencies,
migrations, images, fuzzing) run in a second, scheduled workflow: daily when
the main branch has moved since its last green run, and on demand. They are
then not a merge gate, so a branch that changes what they cover runs them
before it merges.

## Impacted-test runs

Locally, per change, run `make test-impacted` rather than the full suite. It
runs:

- the packages the change touches,
- the packages that depend on them,
- always, the cross-cutting contract suites. List them here as they are
  written: the test that enumerates every endpoint against the authorization
  map, the tests of the lint rules, `make test-tools`.

A change the mapping cannot classify (a dependency manifest, a toolchain
version, a file read at runtime rather than imported) runs the full suite
instead of guessing: a gap in the mapping is not evidence there is nothing to
test. This is a local shortcut only. CI still runs the full suite on every
push, and it is run before merging to the main branch.

## Coverage

Coverage is reported, not gated, with one exception: the entries in
[`coverage-critical.txt`](coverage-critical.txt) stay at **100% line
coverage**, enforced by `make coverage`. Those are the places where a missed
branch is a security or money bug.

The gate measures unit tests only, which constrains what may be listed: the
logic that would be silently and expensively wrong has to be reachable
without its database or broker. That is design pressure and it is meant to
be. Build the query and assert the predicate; classify the error and assert
the class. An entry that does not exist yet is reported as pending, so the
list can name a destination before the work reaches it.
