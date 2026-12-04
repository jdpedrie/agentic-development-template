# Architecture decision records

One file per decision, named `ADR-NNNN-<slug>.md`. An ADR says why we chose X
over Y, so the choice is not re-litigated by a session that never saw the
argument. The
[decision-records skill](../../../.agents/skills/decision-records/SKILL.md)
says when to write one and how.

- **Immutable once accepted.** A decision that changes gets a new ADR that
  supersedes the old one; the old one's status line is the only thing edited.
- **The number is claimed when the file is created**, the next free one,
  never reserved in a plan.
- **Start from [the template](ADR-0000-template.md).**
- `make docs-check` holds the naming, the title, the status line and the
  uniqueness of each number.

| ADR | Decision | Status |
|---|---|---|
| [ADR-0001](ADR-0001-agents-build-under-checked-guardrails.md) | Agents build this repository under checked guardrails | Accepted |
