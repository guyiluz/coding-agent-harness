# Harness Maturity Model

Judge a repo's harness adoption. Levels are cumulative.

| Level | Name | You have it when |
|---|---|---|
| 0 | Bare | No agent docs; agents work from chat prompts alone |
| 1 | Mapped | AGENTS.md map + docs/ installed; agents read before editing |
| 2 | Gated | Constitution active; intake classification happens before code; story packets exist for normal+ work |
| 3 | Proven | Validation reports required to close; TOOL_REGISTRY.md filled; FLAGGED discipline observed |
| 4 | Self-maintaining | doc-gardener sweeps run regularly; decisions accumulate; docs verifiably fresh |
| 5 | Enforced (v2) | Gates checked mechanically in CI, not just by prompts |

## Assessment

Run HARNESS_AUDIT.md checklist; the highest level whose rows all pass is your level.
Record result + date in HARNESS_BACKLOG.md.
