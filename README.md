# coding-agent-harness

A repository harness for coding agents. Turn any repo into an agent-ready workspace
for **Cursor** and **Claude Code**.

The app is what users touch. The harness is what agents touch: where to start, how work
is classified, what proof "done" requires, and which decisions future agents inherit.

## What You Get

- `AGENTS.md` — a ≤100-line map (table of contents, not encyclopedia)
- `docs/` — knowledge base: intake classification, test matrix, architecture boundaries,
  context rules, decisions, story packets, templates
- **Cursor adapter** — strict `alwaysApply` constitution (7 gates), 5 subagents
  (intake-planner, executor, reviewer, validator, doc-gardener), 5 slash commands,
  `.cursorignore`
- **Claude Code adapter** — same agents/commands; constitution as a managed `CLAUDE.md`
  block
- Installer with `--tool cursor|claude|both`, `--merge`, `--override`; existing
  `AGENTS.md`/`CLAUDE.md` preserved via `<!-- harness:begin/end -->` markers

## Install

From your project directory (local clone):

```bash
git clone https://github.com/<owner>/coding-agent-harness /tmp/cah
bash /tmp/cah/scripts/install-harness.sh --tool cursor --yes
```

Existing harness files? `--merge` adds only missing files; `--override` backs up and
replaces. Windows: `scripts/install-harness.ps1` with `-Tool/-Merge/-Override/-Yes`.

After install: fill the marked sections in `docs/TOOL_REGISTRY.md`,
`docs/ARCHITECTURE.md`, and the product paragraph in `AGENTS.md`.

## The Workflow

intake (`/intake`) → story packet → executor implements → reviewer critiques until
APPROVED → validator proves (PASS/FAIL/FLAGGED) → human merges. Agents never merge.

## Background

Built on the ideas in [OpenAI's harness engineering write-up](reference/openai-harness-engineering-codex.md)
and [the AI-ready repository analysis](reference/harness-engineering-ai-ready-repository.md),
modeled after [hoangnb24/repository-harness](https://github.com/hoangnb24/repository-harness).

v2 (planned): mechanical gate enforcement — harness-check script, CI templates,
remediation-injecting lints. See `docs/HARNESS_BACKLOG.md`.
