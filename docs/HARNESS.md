# The Harness: Human-Agent Collaboration Model

**Humans steer. Agents execute.** The app is what users touch; the harness is what agents touch.

## Roles

- **Human:** prioritizes work, supplies product intent, answers open questions, reviews when judgment is required, merges. Humans are the final arbiter — agents never merge.
- **intake-planner:** classifies work, writes story packets and plans. Never edits application code.
- **executor:** implements exactly what the packet says, inside ARCHITECTURE.md boundaries.
- **reviewer:** adversarial critic. Explicit APPROVED / REJECTED verdict against harness rules and acceptance criteria.
- **validator:** runs proofs from TEST_MATRIX.md, writes validation reports. Evidence only; missing proof means FLAGGED, never PASS.
- **doc-gardener:** background sweep for doc drift and golden-principle violations; files findings, proposes fix-ups.

## The Loop

1. Request arrives → intake (`FEATURE_INTAKE.md`) classifies and packets it.
2. executor implements.
3. reviewer critiques → loop 2-3 until APPROVED.
4. validator produces a validation report → PASS required to close.
5. Human merges.

Separate contexts for execution, review, and validation exist so silent failures surface
as explicit REJECTED / FAILED / FLAGGED states instead of convincing hallucinations.

## Principles

- Repository is the system of record. Knowledge not in the repo does not exist for agents.
- State lives in files (packets, plans, decisions), never in chat history.
- Docs travel with the change: behavior changes update affected docs in the same change.
- When an agent struggles, fix the environment (tools, docs, rules) — not the prompt volume.
