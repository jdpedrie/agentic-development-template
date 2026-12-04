# Generating the project

This turns a confirmed [brief](interview.md) into a project that is ready
to work in: the payload copied in, every part of it that is about this
project written, the checks bound to its language, and the first plan in
front of the owner. Nothing used to get there (this directory, `adopt.py`,
the interview) is in the result.

No product code is written here. The first workstream writes it, after the
owner approves the plan.

## 1. Copy the payload

```
python3 adopt.py <target> --project "<name>" --owner "<owner>"
```

It fills in the name, the owner and the date, and initialises a git
repository if there is none. It never overwrites a file that is already
there: it lists them. For each one listed (usually `AGENTS.md`, `Makefile`,
`.gitignore`), read both copies and propose a merge to the owner. Do not use
`--force` on a project with history.

From here on, work in the target.

## 2. Write what is particular to the project

Every part of the payload that must be written is marked with the word FILL
between doubled braces, and `make docs-check` fails while any mark remains.
List them:

```
make docs-check
```

Replace each marked passage with the project's own content and remove the
mark. Where the brief does not answer, do not invent: record the question in
the decision register with a default, and say in the passage that it is open
and which row holds it.

| File | What goes there | From the brief |
|---|---|---|
| `docs/plan/project-brief.md` | The confirmed brief, whole | All of it |
| `AGENTS.md`, "What this repository is" | Three to six sentences an agent can orient from | §2, §3 |
| `AGENTS.md`, "Architecture invariants" | What must stay true, each with its ADR once it has one | §4 |
| `AGENTS.md`, numbered rules | The project's conventions, continuing the numbering | §6 |
| `AGENTS.md`, "Repo at a glance" and "Toolchain" | Where code will live and which way imports run; every tool and its pin | §6 |
| `AGENTS.md`, "Things agents must never do here" | The project's own prohibitions, added to the list | §4, §8 |
| `docs/architecture/README.md` | The specification: purpose and use cases (§1, one numbered subsection per use case), invariants, components, data, interfaces | §2 to §7 |
| `docs/plan/open-decisions.md` | Rows 1 to 3 resolved or given options and a default; a row for every question left open | every "not decided" |
| `docs/plan/interfaces.md` | The conventions table; any name already fixed | §6 |
| `docs/plan/README.md` | Milestones, the status table, sequencing | §5 |
| `docs/guardrails/standing-rules.md` | The owner's keep, change and delete for each rule, their own rules in their words, and the date they reviewed it | §8 |
| `docs/guardrails/tdd-policy.md` | The per-layer table for this system's layers | §6, §7 |
| `docs/guardrails/coverage-critical.txt` | Where a wrong answer is silent and expensive, as paths that do not exist yet | §7 |
| `docs/runbooks/production-release.md` | The release commands, or a statement that row 2 is open | §6 |
| `docs/ops/monitoring.md` | Any number or failure the owner said should be watched | §7 |

Three kinds of statement are kept apart throughout:

- **What the owner said** is in the brief and quoted or cited from it.
- **What is decided** has an ADR
  (`.agents/skills/decision-records/SKILL.md`). Write one for the stack and
  one for the layout.
- **What you chose to fill a gap** is a row in
  `docs/plan/planner-decisions.md`, and is never described as the owner's.

## 3. Bind the checks to the language

1. Write the five scripts in `scripts/stack/` to the contract in
   `docs/development/README.md`. Start from `scripts/stack/examples/` if one
   fits, and delete the examples that do not apply.
2. Pin the toolchain: an exact version file for the language, a `*_VERSION`
   variable in the `Makefile` for each repo-pinned tool, a row in
   `scripts/check-tools.sh` for each per-machine tool.
3. Add the language setup step to `.github/workflows/ci.yaml`, pinned to a
   commit, and the stack's fast linters to `.pre-commit-config.yaml`.
4. Set `component_roots` and `package_docs` in `tools/repocheck/config.json`
   to match the layout.

If the brief leaves the language open, stop and ask. It is the one
technology question the project cannot be generated without.

## 4. Write the first plan

Cut the specification into workstreams in the house format
(`.agents/skills/plan-authoring/SKILL.md`), each with a row in the status
table. The first one starts where this leaves off, so its opening tasks are:

- the smallest real piece of logic the specification names, test first,
  with the failing output pasted;
- a lint rule and a breaking fixture for each convention a linter can hold;
- `make setup && make ci` green on this machine, then on a clean runner,
  with the `status` job required by the main branch's protection.

## 5. Check the result

```
make docs-check test-tools
grep -rn "FILL" --exclude-dir=.git .
```

The first passes; the second finds nothing. Then run `make ci` and report
what it says. With no code yet, some stacks fail a gate for lack of anything
to build; that is the first workstream's opening task, and is said plainly
rather than worked around.

Read the project as its next agent will: open `AGENTS.md` and follow it. If
anything there still describes a template rather than this project, it is
not finished.

Commit, in the project: `docs: the project brief, specification and first
plan`. Commit only; pushing waits for the owner.

## 6. Hand over

Give the owner one page: what the project is as recorded, what you decided
for them and where that is listed, which questions are open and the default
each proceeds under, and the first workstream. Their approval of that plan
is the go to build. From then on the project stands alone; nothing in it
refers back to this repository.
