# Specification

This page is the specification every plan is argued from. It is written from
[the project brief](../plan/project-brief.md): what the owner said is
recorded there, and argued and made precise here. A plan with no
specification to cite invents one, and each session invents a different one.

Number the sections, so a plan can cite `§3.2` and a reviewer can check the
citation.

## 1. Purpose

{{FILL}} What the system does, for whom, and what it deliberately does not do.

## 2. Principles and invariants

{{FILL}} The handful of statements that must stay true as the system grows. Each is
one sentence a reviewer can hold a diff against. Examples of the kind:

- Which store is canonical, and which are rebuildable projections of it.
- What the existence of a row means (known is not processed).
- What every request, row or message must carry (identity, tenant,
  provenance).
- That failures are visible, and how.

Copy the settled ones into `AGENTS.md` under "Architecture invariants", each
with its ADR.

## 3. Components

{{FILL}} One subsection per component: what it owns, what it reads and writes, what
it exposes, how it fails.

## 4. Data

{{FILL}} The stores, what is canonical in each, and who may write where.

## 5. Interfaces

{{FILL}} The external contract. Names that cross a boundary are listed in
[`interfaces.md`](../plan/interfaces.md).

## 6. Open questions

Each one is a row in [the decision register](../plan/open-decisions.md),
with the default that work proceeds under.

## Decisions

Why the system is the way it is: [the decision records](decisions/README.md).
