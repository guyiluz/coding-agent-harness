# Improvement Protocol

How harness rules themselves change, and the golden principles the doc-gardener sweeps.

## Changing a Rule

1. File a HARNESS_BACKLOG.md entry with the friction observed (real case, not theory).
2. Draft the rule change as a decision (`templates/decision.md`) — status: proposed.
3. Human accepts → apply to the constitution/docs in one change (doc sync gate applies).
4. Superseded rules stay in decisions/ marked superseded; never silently deleted.

## Golden Principles (drift sweep targets)

Mechanical, checkable rules that keep the codebase legible to future agent runs:

1. Shared utilities over hand-rolled helpers — duplicates are drift.
2. Validate at boundaries; never build on guessed data shapes.
3. Tests adjacent to code they prove.
4. One file, one responsibility; oversized files split.
5. No dead references: docs/commands/paths that don't exist are removed or fixed.

doc-gardener sweeps these on a regular cadence, files findings to HARNESS_BACKLOG.md,
and proposes small fix-up changes (pay debt continuously, not in bursts).
