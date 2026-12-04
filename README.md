# agent-repo-template

A repository scaffold for building software with AI agents under one
person's direction, so that what gets built is tested, documented and
understood by the next session as well as by the one that wrote it.

It was extracted from a production system built this way over several
months. What is here is the part that was not about that system: the rules,
the plan structure, the decision records, and the checks that hold them.

## Start a project

Open an agent in this repository and tell it what you want to build.
[`AGENTS.md`](AGENTS.md) takes it from there:

1. **It interviews you** ([the interview](bootstrap/interview.md)): who you
   are, what the project is, its use cases, what it must never do, the
   goals, the technology, the data, your rules. About an hour.
2. **You confirm the brief**, a page of what you said in your words.
3. **It generates the project** ([generation](bootstrap/generate.md)) from
   `template/`: the specification, the invariants, your standing rules, the
   stack decision and the scripts that bind the checks to it, the decision
   register and the first plan.
4. **You approve the plan**, and building starts.

No code is written before step 4. The generated project stands alone: it
contains nothing of the interview or the generator, and does not refer back
to this repository.

### By hand

```
python3 adopt.py ~/dev/my-project --project "My Project" --owner "Your Name"
cd ~/dev/my-project
make test-tools                # the checkers' own tests; these pass now
make docs-check                # lists every part still to be written
```

`adopt.py` only copies the payload and fills in the name, the owner and the
date. Every passage that is about your project is marked, and
`make docs-check` fails until each has been written; `bootstrap/generate.md`
says what goes where. It works on a new directory or an existing repository,
never overwrites a file that is already there (it lists them, to merge by
hand), and running it twice changes nothing. `--owner` is the person whose
word gates production and spend; the documents call them "the owner".

It needs `python3` (3.9 or later), `git` and `make`. `make setup` also needs
`pre-commit`, and Go to build the pinned `gitleaks` (or a `gitleaks` binary
of the pinned version placed at `.bin/tools/gitleaks`).

## Why it works

Six ideas carry the whole thing. Everything in `template/` is one of them
made concrete.

1. **Rules live where every agent loads them.** `AGENTS.md` is the single
   entry point (`CLAUDE.md` is a symlink to it) and loads
   `docs/guardrails/standing-rules.md`. A rule given in conversation is
   committed there, not left in one agent's memory, so a second agent and
   the same agent next week follow it too.
2. **A rule that can be a check is a check.** Agents follow rules they have
   read, until something pulls the other way. So links, the plan's status,
   decision numbering, secrets, work markers, critical-path coverage and
   the CI pipeline's shape are all held by commands that fail.
   `docs/guardrails/enforcement.md` maps each rule to what holds it.
3. **Test first, with evidence.** No production code without a failing
   test, and no "passes" without the pasted output. A test written first is
   a specification; one written after is a rationalization.
4. **The plan is what the next session believes.** `docs/plan/README.md`
   answers "what is done". Plans change in the same commit as the work, and
   a checker fails a task marked done with open steps.
5. **Decisions are written down with a default.** An open question gets a
   register row with the assumption work proceeds under, so nothing stops
   to wait for an answer. A settled one gets an ADR. What an agent decided
   on its own is listed separately, so the owner reviews it on a page
   instead of finding it in the code.
6. **The owner gates what cannot be undone.** Production, spend, secrets
   and destructive operations act at their word, one step at a time.
   Everything else is the agent's judgment, stated and recorded.

A seventh, about the system itself: **every lesson becomes a rule, and every
rule that is broken twice becomes a check.** The `capturing-rules` skill is
how that happens.

## What is here

```
AGENTS.md                      for an agent opened here: interview, then generate
bootstrap/
  interview.md                 how to ask, the eight topics, when to stop
  generate.md                  what is written where, and how the result is checked
adopt.py                       copies the payload and fills in name, owner and date
tests/e2e.sh                   adopts into throwaway projects and breaks each rule
template/                      the payload, below
```

## What is in the payload

```
template/
  AGENTS.md                    the entry point: non-negotiables, map, commands, skills
  CLAUDE.md -> AGENTS.md
  .claude/skills -> ../.agents/skills
  .agents/skills/
    plan-authoring/            writing a plan and keeping it true
    decision-records/          register rows, planner decisions, ADRs
    review-loop/               two-stage review, second opinion, when to stop
    capturing-rules/           turning a correction into a rule, and a rule into a check
  docs/
    README.md                  the index every document is reached from
    guardrails/
      standing-rules.md        the owner's rules: production, git, secrets, spend, working together
      ai-development-workflow.md   the five-stage loop, subagents and model tiers, background work
      tdd-policy.md            test first per layer, CI gates, impacted tests, coverage
      documentation-policy.md  the tiers and the rules
      definition-of-done.md    the checklist a report is ticked against
      review-checklist.md      spec compliance, then quality; severities
      enforcement.md           which check holds which rule
      operations-are-jobs.md   repeatable operations are automated, not commands
      coverage-critical.txt    the code held at 100%
    architecture/              the specification stub; decisions/ with a template and ADR-0001
    plan/                      status table, project brief, decision register, planner
                               decisions, interfaces, the workstream format
    ops/                       monitoring backlog, planned rollouts, production change log
    runbooks/                  the release procedure
    development/               the Make contract, the stack scripts, the checkers, CI
  Makefile                     the command contract; `make ci` is everything CI runs
  scripts/
    no-todo.sh                 no untracked work markers
    check-coverage.sh          100% on the critical list; pending for code not written yet
    check-tools.sh             per-machine tool floors
    install-gitleaks.sh, hooks/run-pinned-tool.sh
    stack/                     five scripts that bind the contract to a language;
                               they fail until written. examples/go, examples/python
  tools/repocheck/             the documentation and planning checker, and its tests
  .pre-commit-config.yaml, .github/workflows/ci.yaml, .gitleaks.toml, .gitignore, .editorconfig
```

### What the checker holds

`make docs-check` (`tools/repocheck`, Python standard library only) fails on:

- a relative link that does not resolve, heading fragment included;
- a document under `docs/` that nothing links to;
- a workstream with no row in the status table;
- a task marked done with an unticked step under it;
- an ADR that is misnamed, has no status, or shares a number;
- a duplicated decision number in the register;
- `CLAUDE.md` or `.claude/skills` that is a copy instead of a symlink;
- a skill with bad frontmatter, or one `AGENTS.md` does not list;
- a `make <target>` in a document, workflow or hook config that the
  `Makefile` does not define;
- a CI action not pinned to a commit;
- an unfilled template placeholder;
- (once configured) a component with no `docs/<name>/README.md`, or a
  package with no documentation file.

## What is deliberately not here

- **A language.** The guardrails are the same in any stack. Five small
  scripts bind them to one, and they fail loudly until written, because a
  gate with nothing behind it that passes is worse than no gate.
- **The source project's design rules.** Its rules about its own queue, its
  own database and its own vendors stayed behind. The "Design rules"
  section of the standing rules is nearly empty for the owner to fill.
- **Stack skills** (how to write a test, a migration or an endpoint here).
  Those are written in the project, when the same explanation has been
  given twice.
- **Process skills** (brainstorming, plan writing, TDD, debugging). The
  documents work by hand, and they name the `superpowers` plugin's skills
  for when it is installed.

## Testing the template

```
python3 template/tools/repocheck/repocheck_test.py   # the checker, 31 cases
bash tests/e2e.sh                                    # adopt and run, end to end
```

`tests/e2e.sh` adopts the template into throwaway projects and checks that a
fresh adoption fails the documentation contract until every marked passage
is written, and passes once it is; that an unwritten stack
gate, a broken link, an unindexed document, a falsely done task, a bare work
marker, an uncovered branch and a committed secret each fail; that the Go
example carries `make ci` to green; that the pre-commit hooks pass on the
adopted tree; and that adopting into an existing project overwrites nothing.
Set `E2E_GITLEAKS` to a gitleaks binary of the pinned version to skip
building one.

## Changing the template

The template follows its own rules. A new check starts with a test that
breaks the rule. A rule added to `template/` that a check could hold gets
the check in the same change and a row in `enforcement.md`. When a project
built from this template learns something that is not about that project,
bring it back here.
