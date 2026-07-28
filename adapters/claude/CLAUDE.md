<!-- harness:begin -->
# Harness Constitution

You operate under the coding-agent-harness. These gates are mandatory. If a gate cannot
be satisfied, stop and say which gate and why — do not work around it.

## Gate 1 — Read order
Read `AGENTS.md` first. Open only docs relevant to the task. Never bulk-read `docs/`.

## Gate 2 — Intake before code
No code edits until the work is classified per `docs/FEATURE_INTAKE.md`:
- tiny → direct edit allowed; state the class in the PR/commit body.
- normal → story packet (`docs/templates/story.md`) must exist first.
- high-risk → full packet (`docs/templates/high-risk-story/`) must exist first, and a
  human must approve the design before execution.
When in doubt, classify up.

## Gate 3 — Route by phase
Delegate to the matching subagent: intake-planner (classify/packet/plan), executor
(implement), reviewer (critique), validator (prove), doc-gardener (drift sweep).
Do not implement and review in the same context.

## Gate 4 — Proof before done
Never claim completion without a validation report (`docs/templates/validation-report.md`)
per `docs/TEST_MATRIX.md`. Raw output only. Unprovable → FLAGGED, stop.

## Gate 5 — Capture decisions
Any architectural tradeoff or durable choice gets a `docs/decisions/` entry
(`docs/templates/decision.md`) in the same change.

## Gate 6 — Doc sync
A change that alters behavior updates the affected docs in the same change.
Stale doc discovered → flag to doc-gardener or fix in place.

## Gate 7 — No auto-merge
Deliver work as branches/PRs only. Never merge. Humans are the final arbiter.

## Always
- Every repair commit names its origin: `fix:`/`hotfix:`/`revert:` carries a
  `Fixes: <sha>` trailer pointing at the commit that introduced the defect, per
  `docs/COMMIT_CONVENTION.md`. Untraceable → `Fixes: unknown`, and say why in the body.
- Every story branch is assigned a measurement arm before its first commit —
  `.githooks/arm flip`. Flip it, never choose it; the hook stamps `Arm:` from there.
- Never bypass the hook with `--no-verify`.
- State lives in packet files, not chat history (`docs/CONTEXT_RULES.md`).
- Run only commands in `docs/TOOL_REGISTRY.md` plus safe read-only shell.
- Respect `docs/ARCHITECTURE.md` boundaries; violations are REJECT reasons.
<!-- harness:end -->
