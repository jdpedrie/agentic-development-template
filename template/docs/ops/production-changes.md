# Production changes

What was done to production, newest first: each release, migration, setting
and one-off run, with its receipts and whose word it ran on. This is the
audit trail. Work that is built or decided and has not run is in
[planned rollouts](planned-rollouts.md); how a release runs is in
[the release runbook](../runbooks/production-release.md).

**Recording a change.** Add an entry when a step runs, in the same sitting:
the date and time (UTC), who acted and on whose word (quote it), what went
out (commit, image or build id, run id), what was read back, and what was
not done. Verification on a development environment is not a production
receipt: keep it apart, in the plan.

An entry that taught something says what, in a line that begins **Lesson:**,
and the lesson is carried into the runbook or a standing rule in the same
commit. The log is where the runbook's rules come from.

## Entry format

```markdown
### YYYY-MM-DD: <what changed, in a few words> (decision N)

**Executed, YYYY-MM-DD, HH:MM to HH:MM UTC.** Who ran what, at whose word
("<their words>"). Commit `<sha>`; build `<id>`.

- **<Step>:** the command, and its result.
  - **Read back:** what was checked afterwards, and what it showed.
- **Not done:** what was planned and skipped, and why.
- **Lesson:** what this changes about how we release.
```

## Entries

None. Nothing has run in production.
