# Production release

How a change reaches production: what is true before, the order, the
read-backs, and what is recorded after. Work waiting to go out is in
[planned rollouts](../ops/planned-rollouts.md); what has gone out is in
[the change log](../ops/production-changes.md).

{{FILL}} The commands are not filled in: they depend on
[decision 2](../plan/open-decisions.md) (where this runs). The procedure
around them does not, and holds from the first release.

## Who may do what

- **Production acts at the owner's word, one step at a time.** Pushing the
  main branch, dispatching a deploy, running a migration, changing a
  setting, starting or cancelling a job, and writing a row are each their
  go. A go for one step is not a go for the next, and a go given in one
  session does not carry to another. Read-only checks need no go.
- **Spend above the threshold needs the owner's approval first**
  ([the rule](../guardrails/standing-rules.md#spend)).
- A planned rollout names who acts at each step. An agent never sees a
  secret's value: keys go in at a no-echo prompt or by a script that prints
  nothing, and only a fingerprint is recorded.

## Before

1. **The change is on the main branch, tested, with its docs.** Consolidate
   branches by rebase and fast-forward, no merge commits.
2. **Migration numbers are contiguous on the main branch.** Two branches
   often claim the same number; the one that merges second renumbers, with
   every file that names it.
3. **Readiness travels with what the change depends on.** A new table,
   grant, queue or bucket is a check on the owning service's readiness, in
   the same change.
4. **Read every planned rollout whose change is in the build**, not only the
   one being shipped. List what the build carries by comparing the deployed
   commit with the one going out.
5. **Write the rollout down first** in
   [planned rollouts](../ops/planned-rollouts.md): the order, who acts, each
   command, what to read after, how to back out. The owner reads it before
   the first step.
6. **Grants are in the migration that needs them**, never made by hand, so a
   database can be rebuilt from the repository.

## During

1. One step, then its read-back, then the next go. Do not batch steps
   because the first went well.
2. Migrations before the code that needs them; code that stops using a
   thing before the migration that removes it.
3. If a read-back is not what the plan said, stop and report. Do not
   improvise a repair in production.

## After

1. Record every step that ran in
   [the change log](../ops/production-changes.md), in the same sitting, with
   receipts: commit, build id, run id, counts, and the owner's words.
2. Mark or remove the entry in
   [planned rollouts](../ops/planned-rollouts.md).
3. Anything learned becomes a line in this runbook, linked to the entry
   that taught it, or a [standing rule](../guardrails/standing-rules.md).
4. Any number that had to be looked up by hand to know the release was
   healthy goes in [the monitoring backlog](../ops/monitoring.md).

## Commands

Not written yet. Fill in when decision 2 is settled: how a build is made and
identified, how it is deployed, how a migration is run, how each is read
back, how each is backed out.
