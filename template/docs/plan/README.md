# {{PROJECT}} Project Plan

> **For agentic workers:** this directory is the plan of record. Each
> workstream file under `workstreams/` is an implementation plan in the house
> format ([how plans are written](workstreams/README.md)). Execute them task
> by task under the rules in `docs/guardrails/`. Tick checkboxes and update
> the status table in the same commit as the work.

**Spec:** [`../architecture/README.md`](../architecture/README.md).
**Decisions:** [`../architecture/decisions/`](../architecture/decisions/README.md) and [`open-decisions.md`](open-decisions.md).
**Cross-workstream contracts:** [`interfaces.md`](interfaces.md).
**Decisions an agent made, pending the owner's review:** [`planner-decisions.md`](planner-decisions.md).

## Status

The canonical answer to "what is done". One row per workstream; `make
docs-check` fails when a workstream file has no row. A row says what is true
today, with a date, and is changed in the same commit as the work.

Status is one of **next**, **in progress**, **done**, **paused** (say on
what), or **held** (built, not merged or not released; say where it lives
and what it waits for).

| Workstream | Goal | Status |
|---|---|---|

{{FILL}} No workstreams yet. Add a row for each as it is written.

## Anything paused or held

Nothing. When work is paused on a decision or held back from a release, say
so here, at the top of the plan, with the date, the reason and what ends it.
A pause recorded only in a conversation is discovered by the next session
halfway through building the paused thing.

## Files in this directory

| File | Purpose |
|---|---|
| `README.md` | This overview and the status table |
| [`project-brief.md`](project-brief.md) | What the owner said the project is, in their words; the specification is written from it |
| [`open-decisions.md`](open-decisions.md) | The decisions register, with assumed defaults and gates |
| [`planner-decisions.md`](planner-decisions.md) | Every decision an agent made on the owner's behalf, with how to reverse it |
| [`interfaces.md`](interfaces.md) | The names more than one workstream uses |
| [`workstreams/`](workstreams/README.md) | One implementation plan per workstream |

A line of work that is smaller than a workstream, or that arrives after the
workstreams were cut, gets a pair of files here: `<topic>.md` for the design
and its decisions, and `<topic>-build.md` for the tasks. Add a row above for
each, saying in one sentence what it is, which decision approved it, and its
state.

## Milestones

{{FILL}} None defined yet. A milestone is a state of the whole system that can be
demonstrated, not a date. Name each one, say what is demonstrably true when
it is reached, and list the workstream phases it needs.

## Sequencing

{{FILL}} None yet. When there are several workstreams, record which block which, and
which can run at the same time.
