# Open Decisions Register

Every question that is not settled, and every one that was. Each row has a
**recommended default** so that work can proceed under a stated assumption;
the **gate** is what must happen before the default becomes final. A decision
that is resolved has an ADR, or a dated line in its row saying who resolved
it and how. Nothing here blocks work unless the "Blocks" column says so.

How to keep it
([the decision-records skill](../../.agents/skills/decision-records/SKILL.md)
has the detail):

- **A row is added the moment a question is noticed**, not when it becomes
  urgent. Numbers are never reused; `make docs-check` fails on a duplicate.
- **A plan that relies on a default says so** in its Global Constraints, by
  row number, so that when the decision lands the plans to revisit can be
  found by searching for it.
- **A resolved row is amended, not deleted.** Lead the default column with
  the resolution in bold: `**Resolved by <who> YYYY-MM-DD: <what>.**` and
  the ADR. A later change leads with `**Superseded YYYY-MM-DD by ...**` and
  keeps what it replaced, so the row is the history of the question.
- **Quote the owner when the decision is theirs.** A default an agent picked
  is not the owner's choice
  ([planner decisions](planner-decisions.md) is where those are listed).

| # | Decision | Options | Recommended default (assumption in plan) | Gate / evidence | Blocks |
|---|---|---|---|---|---|
| 1 | Language, framework and stores | {{FILL}} To be listed | None yet | The owner's choice, recorded as an ADR | Every workstream |
| 2 | Where it runs, and how a change reaches production | {{FILL}} To be listed | None yet | The owner's choice; then fill in [the release runbook](../runbooks/production-release.md) | The first release |
| 3 | The spend threshold that needs approval | About $5, or another figure | **About $5** ([standing rules](../guardrails/standing-rules.md#spend)) | {{FILL}} The owner confirms or changes it | Nothing |
