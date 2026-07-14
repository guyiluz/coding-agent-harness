# Harness Components

Inventory of every harness part and its contract. If a part's purpose isn't stated here,
it isn't part of the harness.

| Component | Path (installed) | Contract |
|---|---|---|
| Agent map | `AGENTS.md` | ≤100 lines; table of contents + workflow summary; managed harness block |
| Constitution (Cursor) | `.cursor/rules/harness.mdc` | alwaysApply; the 7 gates |
| Constitution (Claude) | `CLAUDE.md` harness block | same 7 gates, fenced by harness markers |
| Scoped rules | `.cursor/rules/docs-discipline.mdc`, `stories.mdc` | glob-scoped doc/story discipline |
| Subagents | `.cursor/agents/` or `.claude/agents/` | 5 roles per HARNESS.md; shared bodies |
| Commands | `.cursor/commands/` or `.claude/commands/` | thin entry points: intake, plan, review, validate, garden, document |
| Knowledge base | `docs/` | indexed by docs/README.md; progressive disclosure |
| Templates | `docs/templates/` | story, decision, spec-intake, validation-report, high-risk packet |
| Records | `docs/decisions/`, `docs/stories/` | durable decisions; story packets + backlog |
| Retrieval filter | `.cursorignore` | blocks noise dirs from indexing (Cursor only) |

## Change Control

Component contracts change only via IMPROVEMENT_PROTOCOL.md.
