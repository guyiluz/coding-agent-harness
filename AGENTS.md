<!-- harness:begin -->
# AGENTS.md — Agent Map

<!-- On install: replace this paragraph with one paragraph describing the product. -->
This repository uses the coding-agent-harness. You are expected to follow the workflow
below. This file is a map — open linked docs only when your task needs them.

## Workflow Gates (constitution: .cursor/rules/harness.mdc or CLAUDE.md)

1. Read this map first; open only task-relevant docs.
2. No code before intake classification — [docs/FEATURE_INTAKE.md](docs/FEATURE_INTAKE.md).
3. Delegate by phase to the matching subagent (below).
4. No "done" without proof — [docs/TEST_MATRIX.md](docs/TEST_MATRIX.md).
5. Architectural tradeoffs → [docs/decisions/](docs/decisions/README.md).
6. Behavior changes update affected docs in the same change.
7. Agents never merge — PRs only; humans are the final arbiter.

## Subagents

| Agent | Invoke for |
|---|---|
| intake-planner | classify work, write story packets/plans (never edits code) |
| executor | implement per story packet |
| reviewer | adversarial review — APPROVED/REJECTED verdict |
| validator | run proofs, write validation report (FLAGGED if unprovable) |
| doc-gardener | doc drift + golden-principle sweep (background) |

Commands: `/intake`, `/plan`, `/review`, `/validate`, `/garden`, `/document`.

## Where Things Are

| Need | Doc |
|---|---|
| Collaboration model | [docs/HARNESS.md](docs/HARNESS.md) |
| Work classification | [docs/FEATURE_INTAKE.md](docs/FEATURE_INTAKE.md) |
| Proof requirements | [docs/TEST_MATRIX.md](docs/TEST_MATRIX.md) |
| Code boundaries | [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) |
| Allowed commands | [docs/TOOL_REGISTRY.md](docs/TOOL_REGISTRY.md) |
| Token discipline | [docs/CONTEXT_RULES.md](docs/CONTEXT_RULES.md) |
| Terms | [docs/GLOSSARY.md](docs/GLOSSARY.md) |
| Commit format | [docs/COMMIT_CONVENTION.md](docs/COMMIT_CONVENTION.md) |
| Full docs index | [docs/README.md](docs/README.md) |
| Story packets | [docs/stories/](docs/stories/README.md) |
| Templates | docs/templates/ |

## Hard Rules

- Do NOT bulk-read `docs/` — progressive disclosure only.
- New story branch → assign its measurement arm first: `.githooks/arm flip`.
- Every `fix:`/`hotfix:`/`revert:` commit carries `Fixes: <sha>` naming the commit that
  introduced the defect (`docs/COMMIT_CONVENTION.md`). Never `--no-verify`.
- State goes in packet files, not chat history.
- Missing tool/command → FLAG it (TOOL_REGISTRY.md rules); never improvise substitutes.
<!-- harness:end -->
