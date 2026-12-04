# Decisions Made by the Planner, for the Owner's Review

Every decision an agent made on the owner's behalf while planning or
building: a library picked, a pattern adopted, a default assumed where
nobody was asked. Each row says what was chosen, why, and what changes if
the choice is reversed. The owner reviews this page instead of discovering
the choices in the code.

Rows marked **strong** are ones the agent would argue for; **default** means
either choice is fine and this one was picked to keep moving. When the owner
confirms or overturns a row, say so in the row with the date, and move a
confirmed strong choice into an ADR. Superseded rows stay as an audit trail,
marked resolved or reopened.

This page is what keeps attribution honest: a choice listed here is the
agent's, and is never described elsewhere as the owner's.

| # | Area | Chosen | Why | If reversed | Lives in |
|---|---|---|---|---|---|
| 1 | Process | The guardrails in `docs/guardrails/`, as shipped by the template (**strong**) | They are the system the template was extracted from | Edit or delete the guardrail and its check in one commit ([ADR-0001](../architecture/decisions/ADR-0001-agents-build-under-checked-guardrails.md)) | `AGENTS.md`, `docs/guardrails/` |
