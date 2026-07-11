# Cursor Repository Harness — Design Spec

**Date:** 2026-07-11
**Status:** Approved by user (brainstorming session)
**Approach:** A — pure-config harness (no runtime scripts beyond installer; mechanical CI checks deferred)

## Goal

An installable, Cursor-native repository harness modeled on `hoangnb24/repository-harness` and the OpenAI "Harness engineering" article. Turns any repo into an agent-ready workspace: Cursor subagents for each workflow phase, one strict alwaysApply rule binding the workflow, and a full docs knowledge base with progressive disclosure.

This repo (`coding-agent-harness`) is the template + installer. Target projects install via script.

**Update (same session):** also support Claude Code. Installer takes a flag selecting which tool adapter to install (Cursor, Claude Code, or both). Shared core (docs/ + AGENTS.md) is tool-agnostic; only the adapter layer differs.

## Non-goals

- No Rust CLI, SQLite durable layer, or Symphony-style orchestrator (reference repo's heavy layer).
- No mechanical enforcement scripts / CI gates in v1 (Approach B, deferred).
- No Codex adapter in v1 (cheap later: same agent format, `.codex/agents/`).

## Repo Layout

```
coding-agent-harness/
├── AGENTS.md                     # thin shim, table of contents (~100 lines max)
├── README.md                     # what/why/install (template repo readme, not installed)
├── adapters/
│   ├── cursor/                   # installed as .cursor/ in target when --tool cursor
│   │   ├── rules/
│   │   │   ├── harness.mdc       # strict rule — alwaysApply: true, full workflow gate
│   │   │   ├── docs-discipline.mdc  # scoped: globs docs/** — doc update rules
│   │   │   └── stories.mdc       # scoped: globs docs/stories/** — story packet format
│   │   ├── agents/
│   │   │   ├── intake-planner.md
│   │   │   ├── executor.md
│   │   │   ├── reviewer.md       # readonly: true
│   │   │   ├── validator.md      # readonly: true
│   │   │   └── doc-gardener.md   # is_background: true
│   │   ├── .cursorignore         # template — block noise dirs, speed retrieval (installed to target root)
│   │   └── commands/
│   │       ├── intake.md         # /intake — classify + create story packet
│   │       ├── plan.md           # /plan — execution plan for high-risk story
│   │       ├── review.md         # /review — adversarial review loop
│   │       ├── validate.md       # /validate — run test matrix, write report
│   │       └── garden.md         # /garden — doc drift scan
│   └── claude/                   # installed when --tool claude
│       ├── CLAUDE.md             # constitution — same 6 gates as harness.mdc, Claude Code form
│       ├── agents/               # → .claude/agents/ — same 5 subagents, Claude Code frontmatter
│       │   ├── intake-planner.md
│       │   ├── executor.md
│       │   ├── reviewer.md
│       │   ├── validator.md
│       │   └── doc-gardener.md
│       └── commands/             # → .claude/commands/ — same 5 slash commands
│           ├── intake.md
│           ├── plan.md
│           ├── review.md
│           ├── validate.md
│           └── garden.md
├── docs/                         # full knowledge base (installed into target repos)
│   ├── README.md                 # docs index
│   ├── HARNESS.md                # human-agent collaboration model
│   ├── FEATURE_INTAKE.md         # tiny / normal / high-risk classification
│   ├── ARCHITECTURE.md           # architecture discovery + boundary rules
│   ├── TEST_MATRIX.md            # behavior-to-proof validation expectations
│   ├── CONTEXT_RULES.md          # context/token discipline for agents
│   ├── GLOSSARY.md               # shared vocabulary
│   ├── HARNESS_COMPONENTS.md     # inventory of harness parts + their contracts
│   ├── HARNESS_MATURITY.md       # maturity model / adoption levels
│   ├── HARNESS_AUDIT.md          # how to audit harness health
│   ├── HARNESS_BACKLOG.md        # harness improvement backlog
│   ├── IMPROVEMENT_PROTOCOL.md   # how harness rules themselves evolve
│   ├── TOOL_REGISTRY.md          # commands/tools agents may use, per project
│   ├── decisions/
│   │   ├── README.md
│   │   └── 0001-cursor-first-harness.md
│   ├── stories/
│   │   ├── README.md
│   │   ├── backlog.md
│   │   └── epics/README.md
│   └── templates/
│       ├── story.md
│       ├── decision.md
│       ├── spec-intake.md
│       ├── validation-report.md
│       └── high-risk-story/
│           ├── overview.md
│           ├── design.md
│           ├── execplan.md
│           └── validation.md
├── scripts/
│   ├── install-harness.sh        # bash installer
│   ├── install-harness.ps1       # PowerShell twin
│   ├── harness-install-files.txt # manifest — single source of truth for installed files
│   └── README.md
└── reference/                    # source articles (NOT installed)
    ├── harness-engineering-ai-ready-repository.md
    └── openai-harness-engineering-codex.md
```

`docs/superpowers/specs/` (this file) is template-repo-internal; excluded from the install manifest.

## The Strict Rule — `.cursor/rules/harness.mdc`

Frontmatter: `alwaysApply: true`. Target ~80 lines. The constitution. Enforces:

1. **Read order.** Start every task by reading `AGENTS.md` (the map). Then open only the docs relevant to the task — progressive disclosure, never bulk-load `docs/`.
2. **Intake gate.** No code edits until work is classified per `docs/FEATURE_INTAKE.md`:
   - **Tiny** — direct edit allowed (typos, comments, config one-liners).
   - **Normal** — story packet (`docs/templates/story.md`) required first.
   - **High-risk** — full packet (overview / design / execplan / validation) required first.
3. **Agent routing.** Classification determines delegation: intake-planner for classification and packets, executor for implementation, reviewer for critique, validator for proof, doc-gardener for drift.
4. **Proof gate.** No completion claims without a validation report per `docs/TEST_MATRIX.md`, from `docs/templates/validation-report.md`.
5. **Decision capture.** Any architectural tradeoff or durable choice gets a `docs/decisions/` entry (template: `docs/templates/decision.md`).
6. **Doc sync.** A change that alters behavior must update the affected docs in the same change.
7. **No auto-merge.** Agents deliver work as branches/PRs only; a human is the final merge arbiter.

Supporting scoped rules:
- `docs-discipline.mdc` (`globs: docs/**`) — cross-linking requirements, freshness expectations, no orphan docs, decisions immutable once accepted.
- `stories.mdc` (`globs: docs/stories/**`) — story packet structure, ID scheme (US-NNN), acceptance criteria must be testable, status transitions.

## Subagents — `.cursor/agents/*.md`

Cursor subagent format (verified against Cursor docs): markdown + YAML frontmatter with `name`, `description`, `model` (default `inherit`), `readonly`, `is_background`. Invoked automatically via description matching, explicitly via `/agent-name`, or in parallel.

| Agent | Frontmatter | Responsibility |
|---|---|---|
| `intake-planner` | defaults | Classifies work per FEATURE_INTAKE.md, writes story packet from template, produces execution plan for high-risk work. Never edits application code. |
| `executor` | defaults | Implements exactly what the story packet specifies. Follows ARCHITECTURE.md boundaries. Requests reviewer when done. |
| `reviewer` | `readonly: true` | Adversarial critic. Reviews diff against harness rules + story acceptance criteria. Emits explicit APPROVED / REJECTED verdict with reasons. |
| `validator` | `readonly: true` | Executes TEST_MATRIX.md commands, records raw outputs, writes validation report. Evidence only — no interpretation of untested behavior as passing. If a required command is missing/undefined in TOOL_REGISTRY.md, emits explicit FLAGGED status — never fabricates a pass. |
| `doc-gardener` | `is_background: true` | Scans docs vs actual code behavior, flags stale/contradicting docs, proposes fix-up edits. Also sweeps for code drift vs the golden principles in IMPROVEMENT_PROTOCOL.md (duplicated helpers, boundary violations) and files findings to HARNESS_BACKLOG.md. |

**Workflow loop:** `/intake` → intake-planner classifies + packets → executor implements → reviewer critiques → loop until APPROVED → validator produces report → done. Maps to the Executor/Validator/Critic separation pattern: execution, verification, and approval are separate contexts so silent hallucinations surface as explicit REJECTED/FAILED states.

Commands (`.cursor/commands/*.md`) are thin entry points that invoke the matching subagent with the right doc references.

**Claude Code adapter mapping:** same 5 agents in `.claude/agents/*.md` (frontmatter: `name`, `description`, `tools`, `model`). No `readonly`/`is_background` fields — reviewer/validator instead restricted via `tools: Read, Grep, Glob, Bash`. The `harness.mdc` constitution becomes `CLAUDE.md` content (Claude Code auto-loads it; equivalent of alwaysApply). Commands become `.claude/commands/*.md` slash commands. Agent body prompts are shared verbatim between adapters; only frontmatter differs.

## AGENTS.md Shim

~100 lines max. Table of contents, not encyclopedia (OpenAI article lesson). Contains: one-paragraph project description placeholder, the workflow summary (6 gates), pointer table to every `docs/` file with one-line purpose, list of subagents and when to invoke, explicit "do not bulk-read docs/" instruction.

## Installer

`scripts/install-harness.sh` (bash) and `scripts/install-harness.ps1` (PowerShell), mirroring reference repo semantics:

- **`--tool cursor|claude|both`:** selects adapter(s) to install. Default: `cursor`. `cursor` → `adapters/cursor/` copied to target `.cursor/`; `claude` → `adapters/claude/CLAUDE.md` to target root, `agents/` + `commands/` to target `.claude/`; `both` → both adapters.
- **Default:** abort with clear message if target already has `AGENTS.md`, `docs/`, or selected adapter dirs (`.cursor/` / `.claude/` / `CLAUDE.md`) conflicts.
- **`--merge`:** copy only files missing in target; never touch existing files.
- **`--override`:** move conflicting paths to `harness-backup-<timestamp>/`, then install fresh.
- **`--yes`:** skip confirmation prompt.
- Manifest-driven: file list read from `scripts/harness-install-files.txt` (sections per adapter) so both installers share one source of truth.
- Always installs shared core: `AGENTS.md`, `docs/` (minus `superpowers/`). Excludes: `README.md`, `reference/`.
- Remote one-liner supported (curl | bash from raw GitHub) once repo is pushed.

## Error Handling

- Installer: fail fast on conflicts (default mode), never silently overwrite, always print what was copied/skipped/backed up.
- Rule/agent level: gates fail loud — reviewer/validator must emit explicit REJECTED/FAILED rather than proceed.

## Testing / Validation of the Harness Itself

- Installer: run against (1) empty temp dir, (2) dir with pre-existing `AGENTS.md` (expect abort), (3) `--merge` and (4) `--override` scenarios. Verify manifest matches actual repo files.
- Rules/agents: lint frontmatter (valid YAML, required fields), verify every doc referenced in `harness.mdc` / `AGENTS.md` exists, no broken relative links in `docs/`.
- Manual smoke: open template repo in Cursor, confirm rule loads and `/intake` invokes intake-planner.

### Existing CLAUDE.md handling

If the target repo already has a `CLAUDE.md`, the installer never replaces it wholesale. Instead it manages a fenced block:

```
<!-- harness:begin -->
...harness constitution content...
<!-- harness:end -->
```

- No block present → append block to existing `CLAUDE.md` (all modes).
- Block present → leave untouched in `--merge`; rewrite block contents (only between markers) in `--override`.
- No `CLAUDE.md` at all → install ours whole (markers included, so future updates work).

Same marker strategy applies to `AGENTS.md` if the target already has one — harness section is append/update-in-place, user content preserved.

## Deferred to v2 — Mechanical Enforcement

Both source articles stress that prompt-level gates drift; hard constraints belong in CI/hooks, not natural language. v1 ships prompt-level gates only (Approach A, user decision). v2 scope:

- `scripts/harness-check.sh` — validates docs cross-links, manifest freshness, story packet exists for branch, validation report present before PR.
- CI workflow template target repos can adopt (runs harness-check as merge gate).
- Custom lint error messages that inject remediation instructions into agent context.
- Recurring scheduled doc-gardening / drift-sweep automation.

## Build Order

1. `docs/` knowledge base + templates (content foundation everything references)
2. `AGENTS.md` shim
3. `adapters/cursor/` — rules (harness.mdc + scoped), 5 agents, 5 commands
4. `adapters/claude/` — CLAUDE.md constitution, 5 agents, 5 commands (shared bodies, different frontmatter)
5. `scripts/` manifest + installers (`--tool` flag, marker-managed CLAUDE.md/AGENTS.md)
6. `README.md` + move article files to `reference/`
7. Validation pass (links, manifest, installer scenarios incl. existing-CLAUDE.md cases)
