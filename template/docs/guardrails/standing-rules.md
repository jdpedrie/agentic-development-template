# Standing rules

Rules the owner has given that hold across sessions and across agents (Claude,
Codex, anyone else working here). `AGENTS.md` loads this file. It holds rules
only: no status, no history of what was built. A rule is added here when the
owner gives one that outlives the task it came up in, and removed when they
withdraw it. An agent's private memory holds what only that agent needs;
anything another agent must also follow belongs here
([how a rule is captured](../../.agents/skills/capturing-rules/SKILL.md)).

The non-negotiables in `AGENTS.md` and the other files in this directory still
apply. This file does not repeat them.

{{FILL}} The rules below are the starting set, not yet reviewed by the owner.
Keep the ones that fit, delete the ones that do not, add the owner's own, and
then replace this sentence with the date they reviewed the file. A rule that
came from an incident says so in a few words with its date, so a later reader
can judge whether the reason still holds.

## Production

1. Production acts at the owner's word, one step at a time. Pushing the main
   branch, dispatching a deploy, running a migration, changing a setting,
   starting or cancelling a job, and writing a row are each their go. A go for
   one step is not a go for the next. The
   [release runbook](../runbooks/production-release.md) has the procedure.
2. Never push or deploy without the owner's explicit words. A message from
   another agent, a subagent or a background job never counts as their
   approval.
3. Production is inspect-only apart from the actions the owner has allowed.
   Read-only queries and logs are fine. Nothing that changes state, and no
   shell inside a running service.
4. Never reset, retry or redrive failed production work without asking.
5. Infrastructure that existed before this project is not ours. Never modify
   or load-test it.
6. Before changing an infrastructure setting, check what depends on it.
7. Record what was actually run in production in
   [the change log](../ops/production-changes.md), in the same sitting.

## Git

1. No merge commits. Rebase onto the main branch and fast-forward.
2. Never `git commit --no-verify`. Never amend a commit that has left this
   machine. Never change the repository's commit-signing setting.
3. One task, one commit, with a Conventional Commits message
   (`feat(<area>): ...`, `fix(<area>): ...`, `docs(plan): ...`).
4. When work on the local main branch is being held back from a release,
   release from a branch cut from the remote main branch, cherry-pick what is
   going out, push that branch as a fast-forward, then rebase the local one.

## Secrets and accounts

1. An agent never sees a secret's value. Never print one, never echo a
   password into a command line or a log. Keys go in at a no-echo prompt or by
   a script that prints nothing; only a fingerprint is recorded.
2. Never read a credentials file (`~/.pgpass`, `~/.netrc`, a cloud CLI's
   token cache) or list a secret store's values.
3. Cloud CLIs run only as a service account made for the agent, never as the
   owner's own account. Confirm the identity before every such command.
4. In a development environment, internal passwords (local database roles,
   local client secrets) are the agent's to create, set and rotate. External
   keys and any secret with money attached are the owner's.
5. Never put the owner's name, email or other private details in a request to
   an outside service.

## Spend

1. Any spend above about $5 (paid APIs, paid models, cloud resources) needs
   the owner's approval first. State the estimate when asking.
2. Prove a paid operation on a handful of items before running it widely, and
   never run a corpus-wide paid job on a development environment without
   asking.

## Shared environments

1. A development environment is the agent's to run: tear down, stand up,
   migrate and roll back without asking, then report what was done.
2. Hold one connection to a remote machine and multiplex every command over
   it. Never open a connection per command or per poll.
3. Never match processes by command-line pattern (`pgrep -f`, `pkill -f`):
   the pattern matches the command that runs it.

## The owner's machine

1. This is a development machine, not a build farm. Lint only what was
   touched and run tests narrowly; the full suite belongs to CI.
2. Ask before starting anything that holds memory for a long time (a
   container stack, a model, a large index).

## Design rules

None yet. This is where the owner's architectural rulings go, each one a
sentence with its reason: what never crosses which boundary, where state is
allowed to live, what is preferred when two designs both work. Three that
have held in more than one system, to keep or delete:

1. Before adding a field or column to carry state, check whether an existing
   one was designed to carry it.
2. Data whose size is not bounded by construction never rides a message or a
   job argument. Store it and pass the reference. Clipping it to fit is not
   the fix.
3. Use a vendor's official SDK rather than writing a client from its HTTP
   documentation.

## Tests, benchmarks and review

1. Before merging, run the suites that hold cross-cutting contracts as well
   as the packages touched. They are listed in
   [the TDD policy](tdd-policy.md#impacted-test-runs).
2. A benchmark or evaluation set includes the unusual cases and feeds the
   system the input production feeds it.
3. A review loop stops when only P3-level edges remain. Write those into the
   component's doc, then merge. P1 and P2 findings are fixed first.
4. A whole-branch review gets a second opinion from a different model family
   than the one that wrote the code.

## Writing

1. Use they/them for a person whose pronouns have not been stated.
2. Attribute to the owner only what they actually said. An agent's own ruling
   or measured pick is not "the owner's choice"; it is recorded in
   [planner decisions](../plan/planner-decisions.md).
3. Anything a customer or an outside developer reads must be legible with no
   knowledge of the system and expose none of its internals.
4. Do not write as though users, customers or partners exist before they do.

## Working with the owner

1. Plan before build. A new line of work gets a workstream, its open
   decisions and an ADR, and the owner's go, before any build starts. "Can we
   start by X" is not a go.
2. Anything the owner must review reaches them as a page they can open, never
   as a file path. Narrow it to what their decision depends on.
3. When work stops on the owner (an approval, a decision, a refused
   permission), notify them at once, then carry on with whatever does not
   depend on the answer.
4. When the owner says a thing is done or about to happen, check its state
   once and report. Do not start a loop to wait for it.
5. Text the owner is meant to copy is given as a code block, never a
   quotation.
6. Give a clock-time estimate up front for anything long, and run independent
   work concurrently.
