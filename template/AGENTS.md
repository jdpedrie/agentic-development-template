# AGENTS.md

Guidance for AI agents (and humans) working in this repository. `CLAUDE.md` is
a symlink to this file. Read this first, then `docs/guardrails/`, then the ADRs
in `docs/architecture/decisions/`. The project plan is `docs/plan/README.md`.

The owner of this repository is **{{OWNER}}**. "The owner" in every document
here means them. The owner's standing rules for every agent (production, git,
secrets, spend, how to work with them) are in
`docs/guardrails/standing-rules.md`, loaded here:
@docs/guardrails/standing-rules.md

## What this repository is

{{FILL}} `{{PROJECT}}` is not described yet. Replace this paragraph with three
to six sentences: what the system does, who uses it, what it is built from,
and where its specification lives. An agent that reads only this section
should know what it is working on.

## Non-negotiables (read twice)

Each rule names the check that holds it. A rule with no check is a convention,
and conventions decay ([enforcement](docs/guardrails/enforcement.md)).

1. **TDD.** No production code without a failing test first.
   `docs/guardrails/tdd-policy.md`.
2. **Docs travel with code.** `docs/guardrails/documentation-policy.md`.
   Behavior changes, doc changes, same commit. Be **especially diligent when a
   plan changes**: a scope cut, a task done a different way, a decision that
   lands, a workstream paused or unpaused each update the workstream file, the
   status table in `docs/plan/README.md`, `open-decisions.md` and
   `interfaces.md` as applicable, in the same commit. The plan is what the
   next session believes; a plan that drifts is worse than no plan.
3. **Evidence, not claims.** Paste command output for every "passes". Work
   with "just the tests left" is not done
   (`docs/guardrails/definition-of-done.md`).
4. **Immutable names.** Anything another system, a stored row or a client
   depends on by name (wire names, schema columns, public API fields, routing
   keys, permission strings) is listed in `docs/plan/interfaces.md`. Changing
   one is an ADR, not a refactor.
5. **Chokepoints, not conventions.** A rule that must hold everywhere
   (authorization, tenant scoping, quotas, money arithmetic) lives in one
   place every path goes through, with a test that enumerates the paths. A
   handler that re-implements one by hand is a defect even when it is correct
   today.
6. **Failures are visible.** Never return an empty result on a failure. An
   expected, handled failure is reported in the result; an unexpected one
   stops loudly and alerts.
7. **No secrets in the repo, and an agent never sees a secret's value.**
   `gitleaks` runs in pre-commit and CI.
8. **Every hop authenticated.** No new dependency without credentials, local
   development included.
9. **Pinned toolchain, one command contract.** Tool versions are pinned in
   the `Makefile`; every repository command is a Make target; CI, hooks and
   documents call targets and never spell a command out themselves.
10. **Build output goes only to git-ignored directories** (`.bin/`).
11. **Repeatable operations are automated jobs, not commands.** A load,
    refresh, sync, backfill, sweep or rotation runs scheduled, retried,
    resumable and visible, never as a command plus a runbook someone has to
    remember to read. `docs/guardrails/operations-are-jobs.md`.
12. **Readiness travels with what it depends on.** A change that gives a
    service something new it needs before it can work (a dependency,
    credential, grant, migration, queue) adds that need to the service's
    readiness check in the same change. A precondition that first fails when
    work starts is one the gate should have caught.
13. **Use the cheapest check that gives enough confidence.** One package's
    tests over the whole suite, a fake over a live dependency. Check the
    machine's load before a heavy run. The full suite runs in CI and before a
    merge.

{{FILL}} Add the project's own rules below these, starting with the conventions
in `docs/plan/interfaces.md` (naming, time handling, layout, data access).
Each one gets a number, a one-line reason and a check.

## Repo at a glance

```
AGENTS.md              this file; CLAUDE.md is a symlink to it
.agents/skills/        repo skills (listed below); .claude/skills is a symlink
docs/                  see docs/README.md
  guardrails/          the rules every session follows
  architecture/        the specification and the decision records (ADRs)
  plan/                the plan of record: status, workstreams, decisions
  ops/                 monitoring backlog, planned rollouts, production changes
  runbooks/            operations, one page per procedure
scripts/               the checks the Makefile and pre-commit call
  stack/               the five scripts that bind the contract to this stack
tools/repocheck/       the documentation and planning checker, with its tests
scratch/               git-ignored space for spikes and throwaway output
```

{{FILL}} Add where the project's code will live. Say what each top-level
directory is for and which way dependencies run between them, and extend the
map as code arrives.

## Toolchain

Tools come from two places. **Repo-pinned** tools have a `*_VERSION` variable
in the `Makefile` and are installed into `.bin/tools` by `make setup`; never
take one from `PATH`. **Per-machine** tools are only version-checked, by
`scripts/check-tools.sh`.

| Tool | Version | Source | Notes |
|---|---|---|---|
| gitleaks | v8.28.0 | repo-pinned | `make secrets-scan` and the pre-commit hook |
| pre-commit | ≥ 3.3 | per-machine | `.pre-commit-config.yaml`; `make setup` installs the hooks |
| python3 | ≥ 3.9 | per-machine | runs `tools/repocheck`; standard library only |

{{FILL}} Add the language toolchain and the stack's tools. After that, a row for
every tool is added in the same commit that starts using it.

## Common workflows

```
make setup             verify tool versions; install pinned tools and the pre-commit hooks
make build             build everything into ./.bin
make lint              the stack's linters and formatters, in check mode
make test              the full unit suite
make test-impacted     only the tests a change is likely to affect (BASE=<ref>)
make coverage          100% on the coverage-critical list
make secrets-scan      gitleaks over the full history; the hook scans what is staged
make no-todo           no untracked work markers in code
make docs-check        links, the docs index, the plan's status, ADRs, skills, commands
make test-tools        the tests of the repository's own checkers
make ci                everything CI runs, in CI's order
```

`build`, `lint`, `test`, `test-impacted` and `coverage` call
`scripts/stack/*.sh`. Until those are written for this project's stack they
fail and say so ([the stack scripts](docs/development/README.md#the-stack-scripts)).

## Architecture invariants

{{FILL}} None recorded yet. List here the handful of statements that must stay true as
the system grows (what is canonical and what is rebuildable, what a row's
existence means, what every request must carry), each with its ADR.

## Agent skills

| Skill | Use when |
|---|---|
| `.agents/skills/plan-authoring/SKILL.md` | Writing or changing a workstream, a build plan, the status table or the decision register |
| `.agents/skills/decision-records/SKILL.md` | A decision is made, proposed, assumed or reversed; writing an ADR |
| `.agents/skills/review-loop/SKILL.md` | Reviewing a task or a branch, or deciding whether another review round is worth running |
| `.agents/skills/capturing-rules/SKILL.md` | The owner states a rule, corrects an approach, or an incident teaches something that should hold from now on |

Stack skills (how to write tests here, how to write a migration, how to add an
endpoint) are added as the patterns settle. A skill is written when the same
explanation has been given twice.

Process skills from the `superpowers` plugin apply on top when installed:
`brainstorming` before design, `writing-plans` before multi-task work,
`subagent-driven-development` or `executing-plans` to execute,
`test-driven-development` always, `requesting-code-review` and
`verification-before-completion` before claiming done. Without the plugin,
follow `docs/guardrails/ai-development-workflow.md` by hand.

## Where to look for deeper docs

- Project plan: `docs/plan/README.md` (status), `docs/plan/workstreams/`
- Open decisions and their assumed defaults: `docs/plan/open-decisions.md`
- Decisions an agent made on the owner's behalf: `docs/plan/planner-decisions.md`
- Names more than one workstream uses: `docs/plan/interfaces.md`
- Component behavior docs: `docs/<component>/README.md`, named for the
  directory that holds the code
- Runbooks: `docs/runbooks/`
- Monitoring backlog: `docs/ops/monitoring.md`. When work finds a number or
  failure mode that needs a monitor, add a row there in the same commit.
- Rollouts: `docs/ops/planned-rollouts.md` (built, not yet run) and
  `docs/ops/production-changes.md` (what was actually run, with receipts)

## Things agents must never do here

- Mark a task done without pasted test output
- Leave the plan, the status table or a decision out of date after changing
  what they describe
- Rename anything listed in `docs/plan/interfaces.md` without an ADR
- Return an empty result set on a failure
- Add a command or a runbook step for a repeatable operational task instead
  of an automated job
- Skip a hook with `--no-verify`, or lower a gate to get past it
- Commit `.env`, keys, or tokens, or print a secret's value
- Push, deploy, or change production without the owner's explicit word
