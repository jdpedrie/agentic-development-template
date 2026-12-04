# Documentation Policy

Documentation is a deliverable, not a by-product. Because most code here is
written by agents with short memories, the documentation is what carries
intent from one session to the next. If it is not written down, it will be
re-decided, probably differently, next week.

## Tiers

| Tier | Where | What | Enforced by |
|---|---|---|---|
| Inline | Doc comments, docstrings, SQL comments | *Why* a symbol exists and its contract. Every exported identifier. Every package says what it is for, what invariants it holds, and what it deliberately does not do. | The stack's linter; `package_docs` in `tools/repocheck/config.json` |
| Component | `docs/<component>/README.md` and siblings | How the component works: topology, data flow, state machines, failure semantics, operational knobs. Behavior, not setup. | `component_roots` in `tools/repocheck/config.json`; review |
| Decision | `docs/architecture/decisions/ADR-NNNN-*.md` | Why we chose X over Y. Immutable once accepted; superseded by a new ADR, never edited. | `make docs-check` (naming, numbering, status) |
| Plan | `docs/plan/` | What is done, what is next, what is assumed, what is undecided. | `make docs-check` (status table, done tasks) |
| Operations | `docs/runbooks/`, `docs/ops/` | Procedures, the monitoring backlog, planned rollouts, the production change log. | Review |

**ADR numbers are claimed when the ADR is written, not reserved in a plan.**
A plan that says "this becomes ADR-0011" is holding a number it does not own:
any ADR accepted first takes it, and the collision is silent. Plans name the
topic and slug (`ADR-NNNN-metering-transport`); the number is the next free
one at the moment the file is created, and the plan is updated in the same
commit.

## Rules

1. **Every exported symbol has a doc comment** that states the contract:
   inputs, outputs, errors, idempotency, side effects. A comment that
   restates the name is a review rejection.
2. **Every package says what it is for**: its role, the invariants it holds,
   what it deliberately does not do, and which ADRs govern it.
3. **Every schema migration has a header comment** stating what it changes
   and why, and which service reads and writes the objects.
4. **Every configuration variable is documented** in
   `docs/<component>/configuration.md` with type, default, and effect.
   Generate the table from the code when the stack allows, and fail the
   build when the committed table differs.
5. **Changing behavior changes docs in the same commit.** Reviewers check the
   `docs/` diff against the code diff.
6. **Prose style:** short declarative sentences; tables for anything with
   more than three parallel items; no marketing adjectives; state the failure
   mode before the happy path when they differ in importance.
7. **Generated code that agents read is committed**, so they can read it
   without running the toolchain and so generator drift is visible in review.
   CI regenerates and fails on a diff.
8. **The plan's status table is the canonical answer to "what is done."**
   Every workstream has a row in [`docs/plan/README.md`](../plan/README.md),
   and a task marked `— **done**` leaves no unticked steps under it.
   `make docs-check` enforces both. A canonical answer that drifts is worse
   than none, because it is believed.

   Two conventions for recording a finished task, both deliberate:

   - **Tick the steps in place** when the task was built the way it was
     planned.
   - **Write a new `— **done**` heading carrying the evidence, and leave the
     original list below under `Task N (original steps)`**, when the approach
     changed while it was being built. Those boxes are the plan as first
     written; ticking them would be a false claim about what was planned, so
     the check skips archived sections.

9. **A number that needs watching goes in
   [`docs/ops/monitoring.md`](../ops/monitoring.md)** in the same commit that
   found it: what to watch, how we know it matters, where the signal comes
   from, and a starting threshold. A finding that is not written there is
   lost.
10. **A change an outside user can observe updates what they read in the same
    commit**: the public documentation, and a dated changelog entry saying
    what they can now do or must change. Where the public surface is
    generated (an OpenAPI document, a schema), hold this with a test: record
    a digest of the surface beside the changelog and fail until a changed
    surface is recorded against an entry.
11. **What ran in production is recorded where it ran**: a step that runs is
    written into [the change log](../ops/production-changes.md) in the same
    sitting, with its receipts. Verification on a development environment is
    recorded in the plan; it is not a production receipt.

## The `docs/` index

`docs/README.md` is the table of contents. Adding a document means linking it
from there or from an index it links. `make docs-check` fails on a document
nothing links to and on a link that does not resolve, heading fragments
included.

## What not to document

- Restating code in prose ("this loop iterates over the items").
- Setup steps the `Makefile` already encodes. Link to the target instead.
- Anything that will be stale next week: pin dates and versions when you must
  mention them, and prefer describing invariants over current values.
- History of what was built. That is git's job and the plan's.
