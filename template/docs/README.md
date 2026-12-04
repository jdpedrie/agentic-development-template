# Documentation index

Every document under `docs/` is reachable from this page. `make docs-check`
fails on one that is not, and on any link that does not resolve.

## Guardrails: the rules every session follows

| Document | What it holds |
|---|---|
| [Standing rules](guardrails/standing-rules.md) | The owner's rules for every agent: production, git, secrets, spend, how to work with them |
| [AI development workflow](guardrails/ai-development-workflow.md) | The five-stage loop, subagents and model tiers, background work, when to stop and ask |
| [TDD policy](guardrails/tdd-policy.md) | Test first, per layer; exemptions; CI gates; impacted-test runs; coverage |
| [Documentation policy](guardrails/documentation-policy.md) | The tiers, the rules, what not to document |
| [Definition of done](guardrails/definition-of-done.md) | The checklist a report is ticked against |
| [Review checklist](guardrails/review-checklist.md) | Spec compliance, then code quality; severities; output format |
| [Enforcement](guardrails/enforcement.md) | Which check holds which rule, and how to write a new check |
| [Operations are jobs](guardrails/operations-are-jobs.md) | Why a repeatable operation is never a command and a runbook |

`guardrails/coverage-critical.txt` lists the code held at 100% coverage.

## Architecture

| Document | What it holds |
|---|---|
| [Specification](architecture/README.md) | What the system is and the invariants it keeps |
| [Decision records](architecture/decisions/README.md) | The ADRs, in order |

## Plan

| Document | What it holds |
|---|---|
| [Project plan](plan/README.md) | The status table: what is done, next, paused |
| [Workstreams](plan/workstreams/README.md) | How workstream plans are written, and the plans |
| [Project brief](plan/project-brief.md) | What the owner said the project is, taken by interview before anything was specified or built |
| [Open decisions](plan/open-decisions.md) | Every undecided question, with the default work proceeds under |
| [Planner decisions](plan/planner-decisions.md) | What an agent decided on the owner's behalf, and how to reverse it |
| [Interfaces](plan/interfaces.md) | The names more than one workstream depends on |

## Development

| Document | What it holds |
|---|---|
| [Development](development/README.md) | The Make contract, the stack scripts, the checkers, CI |

## Operations

| Document | What it holds |
|---|---|
| [Runbooks](runbooks/README.md) | One page per procedure |
| [Production release](runbooks/production-release.md) | How a change reaches production |
| [Monitoring backlog](ops/monitoring.md) | Every number found that needs a monitor |
| [Planned rollouts](ops/planned-rollouts.md) | Built or decided, not yet run |
| [Production changes](ops/production-changes.md) | What was actually run, with receipts |

## Components

None yet. Each component gets `docs/<component>/README.md`, named for the
directory that holds its code, and a row here.
