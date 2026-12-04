# Monitoring backlog

Every metric, number, or failure mode we have found that needs a monitor. It
collects them until the monitoring backend and alert routing are decided;
then they are built together.

**The convention** (documentation policy, rule 9): when work turns up a
number that should be watched, add a row here in the same commit, even if
the monitor is also a plan task. A row says what to watch, why we know it
matters, where the signal comes from today, and a starting threshold if we
have one. Thresholds are guesses until real traffic says otherwise.

"Why we know" is the incident or the measurement, with its date. A row with
no evidence is a guess about what might matter; a row with evidence is a
lesson that will otherwise be learned twice.

A recurring report reads metrics, not ad hoc queries. When a report needs a
number that has no metric, the fix is a row here and then the metric, not
another query in the report.

## Backlog

| Watch | Why we know | Signal today | Starting threshold | Tracked |
|---|---|---|---|---|
| A service that reports no metrics at all | A service whose telemetry is refused looks healthy on every dashboard built from that telemetry | None yet | Any gap longer than a few minutes | not built |
