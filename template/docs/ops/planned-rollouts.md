# Planned rollouts

Production changes that are built or decided and have not run, each with its
ordered steps and who acts. Every step is at the owner's word unless it says
otherwise. Before releasing, read every entry here whose change is in what
is going out, not only the one being shipped: a build from the main branch
carries everything merged since the last release, and each of those may have
its own gate.

**Keeping it true.** A change that alters an entry's order, prerequisites or
gates updates the entry in the same commit. When a step runs, record it in
[the change log](production-changes.md) and mark or remove it here; when the
whole entry has run, move it there. How a release runs is in
[the release runbook](../runbooks/production-release.md).

## Entry format

```markdown
## <What is going out> (decision N)

**Status (YYYY-MM-DD):** not started | steps 1–2 ran | waiting on <what>

**Built on:** <branch or commit>. **Plan:** <link>.

1. **<Step>.** WHO ACTS (OWNER, OPS, AGENT). The exact command. What must be
   true first.
2. ...

- **What to read after:** the read-backs that prove each step did what it
  should.
- **Back out:** how, and up to which step it is still possible.
- **Left for later, not needed for this release:** ...
- **Other entries this touches:** ...
```

## Entries

None. Nothing is built and waiting.
