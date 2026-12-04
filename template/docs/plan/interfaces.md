# Cross-Workstream Interface Contract

This file is the **spine**. Every name here is used by more than one
workstream, by a stored row, or by something outside the repository. A task
that needs to change one of these names or shapes updates this file and
writes an ADR in the same commit. Names not in this file are local to their
workstream and may change freely.

It exists because two plans written in two sessions will otherwise each
invent a name for the same thing, and both will be built.

## Conventions

{{FILL}} Decide each once, here, and hold it with a lint rule where one can be
written. A convention the project has no use for is deleted, not left
undecided.

| Convention | Rule |
|---|---|
| Module or package root | not decided |
| Environment variable prefix | not decided |
| Time fields | not decided. Pick one form for every layer (code, JSON, SQL), for example `<verb>_time`, and never mix it with another |
| Durations and offsets | not decided. Carry the unit in the name (`duration_ms`) |
| Identifiers | not decided (UUID, ULID, sequence), and what form crosses the public boundary |
| Money | not decided. Integer minor units; never a float |
| Logging | not decided. One library, injected, with one spelling for field names |

## 1. Packages and their public surface

None yet. For each shared package: its import path, the workstream that owns
it, and the exported names other workstreams call, with exact signatures.

## 2. Wire names

None yet. Anything a running system refers to by string: job and task
names, queue and topic names, event types, permission strings. Once
deployed, each is immutable.

## 3. Schema

None yet. Tables and columns more than one component reads, and which role
may write each.

## 4. External contract

None yet. The public API's operations and fields, and where the published
definition lives.
