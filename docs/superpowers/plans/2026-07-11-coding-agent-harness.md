# coding-agent-harness Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build an installable repository harness for coding agents — shared docs core + Cursor and Claude Code adapters + bash/PowerShell installer with `--tool` selection.

**Architecture:** Pure-config template repo (Approach A). Shared tool-agnostic core (`AGENTS.md` + `docs/`), per-tool adapter directories (`adapters/cursor/`, `adapters/claude/`) copied into targets by a manifest-driven installer. No runtime code beyond installers.

**Tech Stack:** Markdown, Cursor `.mdc` rules, Cursor/Claude Code subagent format, bash, PowerShell.

## Global Constraints

- Spec: `docs/superpowers/specs/2026-07-11-cursor-repository-harness-design.md` — source of truth.
- `AGENTS.md` must stay ≤ 100 lines. It is a map, never an encyclopedia.
- `adapters/cursor/rules/harness.mdc` targets ~80 lines, `alwaysApply: true`, exactly 7 gates.
- Agent body prompts shared verbatim between adapters; only frontmatter differs.
- Every doc in `docs/` (except `superpowers/`) must be reachable by relative link from `docs/README.md`.
- Installer default mode aborts on conflict; `--merge` never touches existing files; `--override` backs up to `harness-backup-<timestamp>/`.
- Existing target `CLAUDE.md`/`AGENTS.md` managed via `<!-- harness:begin -->` / `<!-- harness:end -->` fenced block — never wholesale replaced.
- Installed set = `AGENTS.md` + `docs/` (minus `superpowers/`) + selected adapter(s). Never installed: `README.md`, `reference/`, `docs/superpowers/`.
- Repo root: `/Users/guy/repos/coding-agent-harness`. All commands run from there.
- Commit after every task. Messages end with `Co-Authored-By: Claude Fable 5 <noreply@anthropic.com>`.

---

### Task 1: Repo scaffold

**Files:**
- Create: `reference/` (move both article files into it), `.gitignore`

**Interfaces:**
- Produces: `reference/harness-engineering-ai-ready-repository.md`, `reference/openai-harness-engineering-codex.md` — paths used by README (Task 15).

- [ ] **Step 1: Move articles, add .gitignore**

```bash
mkdir -p reference
git mv harness-engineering-ai-ready-repository.md reference/
git mv openai-harness-engineering-codex.md reference/
cat > .gitignore <<'EOF'
.DS_Store
harness-backup-*/
/tmp/
EOF
```

- [ ] **Step 2: Verify**

Run: `ls reference/ && git status --short`
Expected: two md files in `reference/`, renames staged.

- [ ] **Step 3: Commit**

```bash
git add -A && git commit -m "chore: move source articles to reference/, add gitignore

Co-Authored-By: Claude Fable 5 <noreply@anthropic.com>"
```

---

### Task 2: docs/templates/

**Files:**
- Create: `docs/templates/story.md`, `docs/templates/decision.md`, `docs/templates/spec-intake.md`, `docs/templates/validation-report.md`, `docs/templates/high-risk-story/overview.md`, `docs/templates/high-risk-story/design.md`, `docs/templates/high-risk-story/execplan.md`, `docs/templates/high-risk-story/validation.md`

**Interfaces:**
- Produces: template paths referenced by FEATURE_INTAKE.md (Task 3), rules (Task 8), agents (Task 9).

- [ ] **Step 1: Write `docs/templates/story.md`**

```markdown
# US-NNN: <short title>

**Status:** draft | ready | in-progress | in-review | validated | done
**Risk class:** tiny | normal | high-risk
**Created:** YYYY-MM-DD

## Intent

One paragraph: what the user/product needs and why. Product intent, not implementation.

## Scope

- In scope: ...
- Out of scope: ...

## Acceptance Criteria

Each criterion must be testable. Format: "Given <state>, when <action>, then <observable result>".

1. Given ..., when ..., then ...
2. ...

## Affected Contracts

Which product behaviors / APIs / docs this touches. Link the relevant `docs/` files.

## Proof Plan

Which TEST_MATRIX.md rows prove each criterion. Name the exact commands.

| Criterion | Proof command | Expected evidence |
|---|---|---|
| 1 | `...` | ... |

## Notes / Decisions

Link any `docs/decisions/` entries created for this story.
```

- [ ] **Step 2: Write `docs/templates/decision.md`**

```markdown
# NNNN: <decision title>

**Status:** proposed | accepted | superseded by NNNN
**Date:** YYYY-MM-DD
**Story:** US-NNN (if applicable)

## Context

What situation forced a choice. Constraints that mattered.

## Decision

What was decided, stated as a rule future agents can follow.

## Alternatives Considered

- Option A — why rejected
- Option B — why rejected

## Consequences

What this makes easier, what it makes harder, what future agents must now do differently.
```

- [ ] **Step 3: Write `docs/templates/spec-intake.md`**

```markdown
# Spec Intake: <request title>

**Date:** YYYY-MM-DD
**Requested by:** <human>

## Raw Request

The request verbatim, before interpretation.

## Interpretation

What the agent believes is being asked. Ambiguities listed explicitly with the chosen reading.

## Classification

**Risk class:** tiny | normal | high-risk — per `docs/FEATURE_INTAKE.md` criteria. Justify in one sentence.

## Decomposition

If larger than one story: list of proposed stories (US-NNN titles), dependency order.

## Open Questions

Questions only the human can answer. Blockers marked.
```

- [ ] **Step 4: Write `docs/templates/validation-report.md`**

```markdown
# Validation Report: US-NNN

**Date:** YYYY-MM-DD
**Validator:** <agent/human>
**Verdict:** PASS | FAIL | FLAGGED

## Evidence

One row per acceptance criterion. Raw output required — no paraphrased results.

| # | Criterion | Command run | Raw output (trimmed) | Result |
|---|---|---|---|---|
| 1 | ... | `...` | ``...`` | PASS/FAIL |

## FLAGGED Items

Anything untestable: missing command in TOOL_REGISTRY.md, environment gap, undefined expectation.
FLAGGED means "could not prove" — it is never converted to PASS by reasoning.

## Doc Sync Check

- [ ] Affected docs updated in this change (list them)
- [ ] New decisions recorded in `docs/decisions/`
```

- [ ] **Step 5: Write the four `docs/templates/high-risk-story/` files**

`overview.md`:
```markdown
# US-NNN Overview: <title>

**Risk class:** high-risk — why: <blast radius / irreversibility / contract change>

## Intent

Product intent, one paragraph.

## Success Definition

Observable end state that means "done".

## Blast Radius

Systems, data, users affected if this goes wrong. Rollback strategy.

## Packet

- [design.md](design.md) — approach and alternatives
- [execplan.md](execplan.md) — ordered steps with checkpoints
- [validation.md](validation.md) — proof obligations
```

`design.md`:
```markdown
# US-NNN Design

## Constraints

Hard requirements from ARCHITECTURE.md boundaries and existing decisions.

## Approach

Chosen design. Diagrams/pseudocode where words are ambiguous.

## Alternatives

2-3 alternatives with reasons for rejection.

## New Decisions

Decisions this design commits to — each gets a `docs/decisions/` entry when accepted.
```

`execplan.md`:
```markdown
# US-NNN Execution Plan

Ordered, checkpointed. Each step small enough to review alone.

- [ ] Step 1: <action> — proof: <command/observation>
- [ ] Step 2: ...

## Checkpoints

After which steps a human or reviewer agent must approve before continuing.

## Rollback

How to abort safely from each checkpoint.
```

`validation.md`:
```markdown
# US-NNN Validation Obligations

What must be proven before this story closes. Filled during design, executed by validator.

| Behavior | Proof method | Command | Expected |
|---|---|---|---|
| ... | test / manual / log check | `...` | ... |

Completed run goes to a validation report (`docs/templates/validation-report.md`).
```

- [ ] **Step 6: Verify and commit**

Run: `ls docs/templates/ docs/templates/high-risk-story/`
Expected: 4 files + 4 files.

```bash
git add docs/templates && git commit -m "feat: add story, decision, intake, and validation templates

Co-Authored-By: Claude Fable 5 <noreply@anthropic.com>"
```

---

### Task 3: Core docs — README, HARNESS, FEATURE_INTAKE, TEST_MATRIX, ARCHITECTURE

**Files:**
- Create: `docs/README.md`, `docs/HARNESS.md`, `docs/FEATURE_INTAKE.md`, `docs/TEST_MATRIX.md`, `docs/ARCHITECTURE.md`

**Interfaces:**
- Produces: doc paths referenced by AGENTS.md (Task 7), rules (Task 8), agents (Task 9). `docs/README.md` is the docs index — every later doc task must add its files here (already listed below, complete).

- [ ] **Step 1: Write `docs/README.md`** (complete index — later tasks create the listed files; links valid by Task 6)

```markdown
# Harness Docs Index

Read `../AGENTS.md` first. Open only what your task needs — never bulk-read this directory.

## Workflow

| Doc | Read when |
|---|---|
| [HARNESS.md](HARNESS.md) | You want the human-agent collaboration model |
| [FEATURE_INTAKE.md](FEATURE_INTAKE.md) | Classifying incoming work (tiny / normal / high-risk) |
| [TEST_MATRIX.md](TEST_MATRIX.md) | Proving work is done |
| [ARCHITECTURE.md](ARCHITECTURE.md) | Touching code structure or boundaries |
| [CONTEXT_RULES.md](CONTEXT_RULES.md) | Managing your own context/token budget |
| [TOOL_REGISTRY.md](TOOL_REGISTRY.md) | Finding which commands this project allows |
| [GLOSSARY.md](GLOSSARY.md) | A term is ambiguous |

## Harness Meta (maintaining the harness itself)

| Doc | Read when |
|---|---|
| [HARNESS_COMPONENTS.md](HARNESS_COMPONENTS.md) | What parts exist and their contracts |
| [HARNESS_MATURITY.md](HARNESS_MATURITY.md) | Judging adoption level of a repo |
| [HARNESS_AUDIT.md](HARNESS_AUDIT.md) | Auditing harness health |
| [HARNESS_BACKLOG.md](HARNESS_BACKLOG.md) | Recording harness improvement ideas |
| [IMPROVEMENT_PROTOCOL.md](IMPROVEMENT_PROTOCOL.md) | Changing harness rules themselves |

## Records

- [decisions/](decisions/README.md) — durable decisions (ADRs)
- [stories/](stories/README.md) — story packets and backlog
- [templates/](templates/story.md) — story, decision, spec-intake, validation-report, high-risk packet
```

- [ ] **Step 2: Write `docs/HARNESS.md`**

```markdown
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
```

- [ ] **Step 3: Write `docs/FEATURE_INTAKE.md`**

```markdown
# Feature Intake: Work Classification

Every request is classified before any code edit. When in doubt, classify up, not down.

## Classes

### Tiny
Definition: no behavior change visible to users or callers; single file or trivially local.
Examples: typo, comment, log message wording, config value with documented range.
Process: edit directly. No packet. Still subject to review gate and doc sync.

### Normal
Definition: behavior change with local blast radius; contracts stable.
Examples: new endpoint field, UI element, bugfix altering observable behavior.
Process: story packet from `templates/story.md` BEFORE code. Acceptance criteria testable.
Executor implements only what the packet says.

### High-risk
Definition: any of — irreversible data change, auth/security surface, public contract
change, cross-domain refactor, migration, dependency with new capabilities.
Process: full packet from `templates/high-risk-story/` (overview, design, execplan,
validation) BEFORE code. Human approval of design REQUIRED before execution.

## Classification Procedure

1. Restate the request (spec intake: `templates/spec-intake.md` for anything non-obvious).
2. Score: behavior change? blast radius? reversibility? contract impact?
3. Record class in the story packet. If tiny, state the class in the commit/PR body.
4. Oversized request → decompose into stories in `stories/backlog.md`, classify each.
```

- [ ] **Step 4: Write `docs/TEST_MATRIX.md`**

```markdown
# Test Matrix: Behavior-to-Proof

Done means proven. This matrix maps behavior types to required proof. Projects adapt the
Command column in `TOOL_REGISTRY.md`; the proof obligations stay.

| Behavior type | Required proof | Command source |
|---|---|---|
| Pure logic / unit behavior | Unit test, red→green shown | TOOL_REGISTRY.md → `test:unit` |
| API / contract behavior | Integration test or recorded request/response | TOOL_REGISTRY.md → `test:integration` |
| UI behavior | E2E test or screenshot/recording of the flow | TOOL_REGISTRY.md → `test:e2e` |
| Bugfix | Failing repro test first, passing after | same as behavior type |
| Config / infra change | Boot/deploy in isolated env + health check output | TOOL_REGISTRY.md → `run:dev` |
| Docs-only change | Links resolve, referenced commands exist | link check |

## Rules

- Evidence is raw command output, captured in a validation report
  (`templates/validation-report.md`). Paraphrased success is not evidence.
- A proof command missing from `TOOL_REGISTRY.md` → validator emits **FLAGGED**, names
  the gap, and stops. FLAGGED is never argued into PASS.
- Tests live adjacent to the code they prove, not in distant global suites, so agents
  can infer boundary conditions locally.
```

- [ ] **Step 5: Write `docs/ARCHITECTURE.md`**

```markdown
# Architecture: Discovery and Boundaries

This file is a template shell. On install, the target project fills the marked sections.
The rules section applies everywhere.

## Project Map  <!-- fill on install -->

Top-level domains/packages and one line each on responsibility.

| Path | Domain | Responsibility |
|---|---|---|
| _fill_ | | |

## Layering  <!-- fill on install -->

Allowed dependency direction between layers (e.g. Types → Config → Repo → Service → UI).
Cross-cutting concerns enter through one named interface. Anything else is disallowed.

## Boundary Rules (always apply)

- Dependencies point one direction; no cycles between domains.
- Parse and validate data at boundaries; interiors trust their inputs.
- Prefer dependencies simple enough to reason about in-repo ("boring" wins).
- Shared helpers live in shared packages — no hand-rolled duplicates per domain.
- One file, one responsibility. A file that needs scrolling to summarize is too big.
- Structural violations are review-REJECT reasons, not style suggestions.

## Discovery Procedure (for agents entering unmapped code)

1. Read this file's Project Map. Missing/stale → flag to doc-gardener, then explore.
2. Locate the domain owning your change; read only that domain's code and adjacent tests.
3. Note discovered boundaries here in the same change (doc sync gate).
```

- [ ] **Step 6: Verify and commit**

Run: `ls docs/*.md | wc -l` → Expected: 5 (plus superpowers dir untouched).

```bash
git add docs && git commit -m "feat: add core workflow docs (index, harness, intake, test matrix, architecture)

Co-Authored-By: Claude Fable 5 <noreply@anthropic.com>"
```

---

### Task 4: Context and tooling docs — CONTEXT_RULES, GLOSSARY, TOOL_REGISTRY

**Files:**
- Create: `docs/CONTEXT_RULES.md`, `docs/GLOSSARY.md`, `docs/TOOL_REGISTRY.md`

- [ ] **Step 1: Write `docs/CONTEXT_RULES.md`**

```markdown
# Context Rules: Token Discipline for Agents

Model attention degrades as context fills — reasoning quality collapses well before the
window is technically full. Treat context as the scarcest resource.

## Rules

1. **Map first, fetch on demand.** Start from `AGENTS.md`. Open docs/files only when the
   task needs them. Never bulk-read `docs/` or whole directories.
2. **State in files, not history.** Progress, decisions, and plans go into the story
   packet as you work. Assume your chat history disappears at any moment.
3. **Scout before loading.** For unfamiliar code, list/skim before reading whole files.
   Read the owning domain only (see ARCHITECTURE.md discovery procedure).
4. **Drop what you're done with.** Do not re-quote large file contents into notes or
   packets; reference paths and line ranges.
5. **Guidance is scoped.** Rules attach to globs (see `.cursor/rules/`). If everything
   were always-on, nothing would be signal.
6. **Binary and generated content is invisible.** Specs belong in Markdown, fixtures in
   CSV/SQL. Flag any load-bearing binary docs (xlsx/pdf) to the backlog.
```

- [ ] **Step 2: Write `docs/GLOSSARY.md`**

```markdown
# Glossary

| Term | Meaning here |
|---|---|
| Harness | The repo-level config (docs, rules, agents, templates) that lets coding agents work reliably. Not the app. |
| Story packet | The files describing one unit of work: story.md, or the 4-file high-risk packet. |
| Risk class | tiny / normal / high-risk — see FEATURE_INTAKE.md. |
| Gate | A rule in the constitution (`harness.mdc` / `CLAUDE.md`) that blocks progress until satisfied. |
| Proof | Raw command output evidencing an acceptance criterion. See TEST_MATRIX.md. |
| FLAGGED | Validator status: "could not prove". Never equivalent to PASS or FAIL. |
| Constitution | The always-applied rule file binding the workflow: `.cursor/rules/harness.mdc` or the harness block in `CLAUDE.md`. |
| Adapter | Tool-specific packaging of the harness (Cursor vs Claude Code). Shared core is identical. |
| Doc sync | Gate: behavior changes update affected docs in the same change. |
| Golden principles | Mechanical code-consistency rules in IMPROVEMENT_PROTOCOL.md, swept by doc-gardener. |
| Blast radius | Everything that breaks if a change is wrong. Drives risk class. |
```

- [ ] **Step 3: Write `docs/TOOL_REGISTRY.md`**

```markdown
# Tool Registry

Single place where this project declares the commands agents may run. One obvious
command per action. Filled on install; keys below are the standard contract that
TEST_MATRIX.md and the validator reference.

| Key | Command | Notes |
|---|---|---|
| `run:dev` | _fill on install_ | start app locally |
| `test:unit` | _fill on install_ | unit suite |
| `test:integration` | _fill on install_ | integration suite (delete row if N/A) |
| `test:e2e` | _fill on install_ | end-to-end suite (delete row if N/A) |
| `lint` | _fill on install_ | lint + format check |
| `build` | _fill on install_ | production build |

## Rules

- Agents run only commands listed here plus universally safe read-only shell.
- A needed-but-missing key is a FLAGGED condition (see TEST_MATRIX.md) and a
  HARNESS_BACKLOG.md entry — agents do not improvise substitutes.
- New tooling lands here in the same change that introduces it (doc sync gate).
```

- [ ] **Step 4: Verify and commit**

Run: `ls docs/*.md | wc -l` → Expected: 8.

```bash
git add docs && git commit -m "feat: add context rules, glossary, and tool registry docs

Co-Authored-By: Claude Fable 5 <noreply@anthropic.com>"
```

---

### Task 5: Harness-meta docs — COMPONENTS, MATURITY, AUDIT, BACKLOG, IMPROVEMENT_PROTOCOL

**Files:**
- Create: `docs/HARNESS_COMPONENTS.md`, `docs/HARNESS_MATURITY.md`, `docs/HARNESS_AUDIT.md`, `docs/HARNESS_BACKLOG.md`, `docs/IMPROVEMENT_PROTOCOL.md`

- [ ] **Step 1: Write `docs/HARNESS_COMPONENTS.md`**

```markdown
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
| Commands | `.cursor/commands/` or `.claude/commands/` | thin entry points: intake, plan, review, validate, garden |
| Knowledge base | `docs/` | indexed by docs/README.md; progressive disclosure |
| Templates | `docs/templates/` | story, decision, spec-intake, validation-report, high-risk packet |
| Records | `docs/decisions/`, `docs/stories/` | durable decisions; story packets + backlog |
| Retrieval filter | `.cursorignore` | blocks noise dirs from indexing (Cursor only) |

## Change Control

Component contracts change only via IMPROVEMENT_PROTOCOL.md.
```

- [ ] **Step 2: Write `docs/HARNESS_MATURITY.md`**

```markdown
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
```

- [ ] **Step 3: Write `docs/HARNESS_AUDIT.md`**

```markdown
# Harness Audit

Periodic health check. Run quarterly or after any harness change.

## Checklist

- [ ] `AGENTS.md` ≤100 lines; every link resolves
- [ ] Every `docs/*.md` reachable from `docs/README.md`; no orphan docs
- [ ] ARCHITECTURE.md Project Map matches the actual tree (spot-check 3 paths)
- [ ] TOOL_REGISTRY.md commands actually run (execute each once)
- [ ] Last 5 merged changes: risk class recorded? packet exists for normal+? validation report for closures?
- [ ] Decisions: any architectural choice in last 5 changes missing a decisions/ entry?
- [ ] Stale docs: grep docs/ for paths/commands that no longer exist
- [ ] Templates unmodified drift: diff against harness source if installed from template

## Output

File findings as entries in HARNESS_BACKLOG.md with severity (blocker / debt / nice).
Update the maturity level record.
```

- [ ] **Step 4: Write `docs/HARNESS_BACKLOG.md`**

```markdown
# Harness Backlog

Improvement ideas and audit findings for the harness itself (not product work — product
work goes to `stories/backlog.md`).

Format: `- [severity] YYYY-MM-DD — finding — proposed fix — status`

## Open

- [debt] 2026-07-11 — v1 gates are prompt-level only — v2: mechanical enforcement
  (harness-check script, CI gate, remediation-injecting lints) — planned

## Done

(none yet)
```

- [ ] **Step 5: Write `docs/IMPROVEMENT_PROTOCOL.md`**

```markdown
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
```

- [ ] **Step 6: Verify and commit**

Run: `ls docs/*.md | wc -l` → Expected: 13.

```bash
git add docs && git commit -m "feat: add harness-meta docs (components, maturity, audit, backlog, improvement protocol)

Co-Authored-By: Claude Fable 5 <noreply@anthropic.com>"
```

---

### Task 6: decisions/ and stories/ skeletons

**Files:**
- Create: `docs/decisions/README.md`, `docs/decisions/0001-cursor-first-harness.md`, `docs/stories/README.md`, `docs/stories/backlog.md`, `docs/stories/epics/README.md`

- [ ] **Step 1: Write `docs/decisions/README.md`**

```markdown
# Decisions

Durable decisions (ADRs) future agents inherit instead of re-deriving.
One file per decision, numbered `NNNN-kebab-title.md`, template: `../templates/decision.md`.
Accepted decisions are immutable — supersede, don't edit.

| # | Title | Status |
|---|---|---|
| 0001 | [Cursor-first harness with Claude Code adapter](0001-cursor-first-harness.md) | accepted |
```

- [ ] **Step 2: Write `docs/decisions/0001-cursor-first-harness.md`**

```markdown
# 0001: Cursor-first harness with Claude Code adapter

**Status:** accepted
**Date:** 2026-07-11

## Context

Building an installable repository harness modeled on repository-harness and OpenAI's
harness-engineering write-up. Primary tool is Cursor; Claude Code support requested.
Reference repo ships a Rust CLI + SQLite layer we don't need for v1.

## Decision

Pure-config harness (no runtime). Shared tool-agnostic core (AGENTS.md + docs/), thin
per-tool adapters. Cursor adapter is primary; Claude Code adapter shares agent bodies
verbatim, differing only in frontmatter and constitution packaging. Installer selects
via `--tool cursor|claude|both`.

## Alternatives Considered

- Mechanical enforcement layer in v1 — deferred to v2 (scope; see HARNESS_BACKLOG.md).
- Full reference clone incl. CLI/state layer — weeks of scope, little v1 value.

## Consequences

Gates are prompt-level until v2. Adapters must never fork agent-body content — a shared
body edited in one adapter must be synced to the other in the same change.
```

- [ ] **Step 3: Write `docs/stories/README.md`**

```markdown
# Stories

Story packets and backlog. IDs: `US-NNN`, sequential, never reused.

- `backlog.md` — unstarted stories, one line each
- `US-NNN-kebab-title.md` — normal-risk packets (template: `../templates/story.md`)
- `epics/ENN-kebab-title/` — grouped stories; high-risk packets live as
  `US-NNN-title/{overview,design,execplan,validation}.md` (templates: `../templates/high-risk-story/`)

Status lives inside each packet. A story closes only with a PASS validation report.
```

- [ ] **Step 4: Write `docs/stories/backlog.md`**

```markdown
# Story Backlog

Format: `- US-NNN — title — risk class — one-line intent`

(empty — populated by intake)
```

- [ ] **Step 5: Write `docs/stories/epics/README.md`**

```markdown
# Epics

Directories `ENN-kebab-title/` grouping related stories. Each epic dir contains a
README.md stating the epic goal and listing member stories with status.
```

- [ ] **Step 6: Verify all docs links resolve, then commit**

Run:
```bash
cd /Users/guy/repos/coding-agent-harness && \
grep -oE '\]\(([^)#]+)\)' docs/README.md docs/decisions/README.md docs/stories/README.md | \
sed 's/](\(.*\))/\1/' | while IFS=: read f link; do
  base=$(dirname "$f"); [ -e "$base/$link" ] || echo "BROKEN: $f -> $link"
done
```
Expected: no `BROKEN:` lines.

```bash
git add docs && git commit -m "feat: add decisions and stories skeletons with first ADR

Co-Authored-By: Claude Fable 5 <noreply@anthropic.com>"
```

---

### Task 7: AGENTS.md shim

**Files:**
- Create: `AGENTS.md`

**Interfaces:**
- Produces: harness marker block format `<!-- harness:begin -->` / `<!-- harness:end -->` — installer (Task 13) depends on these exact marker strings.

- [ ] **Step 1: Write `AGENTS.md`** (entire file inside markers so installer can manage it)

```markdown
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

Commands: `/intake`, `/plan`, `/review`, `/validate`, `/garden`.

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
| Full docs index | [docs/README.md](docs/README.md) |
| Story packets | [docs/stories/](docs/stories/README.md) |
| Templates | docs/templates/ |

## Hard Rules

- Do NOT bulk-read `docs/` — progressive disclosure only.
- State goes in packet files, not chat history.
- Missing tool/command → FLAG it (TOOL_REGISTRY.md rules); never improvise substitutes.
<!-- harness:end -->
```

- [ ] **Step 2: Verify line count ≤100 and links resolve**

Run: `wc -l < AGENTS.md` → Expected: ≤100.
Run the link-check loop from Task 6 Step 6 against `AGENTS.md`. Expected: no BROKEN lines.

- [ ] **Step 3: Commit**

```bash
git add AGENTS.md && git commit -m "feat: add AGENTS.md map shim with harness markers

Co-Authored-By: Claude Fable 5 <noreply@anthropic.com>"
```

---

### Task 8: Cursor rules + .cursorignore

**Files:**
- Create: `adapters/cursor/rules/harness.mdc`, `adapters/cursor/rules/docs-discipline.mdc`, `adapters/cursor/rules/stories.mdc`, `adapters/cursor/.cursorignore`

**Interfaces:**
- Produces: `harness.mdc` gate text — Task 11 reuses it as the CLAUDE.md constitution body.

- [ ] **Step 1: Write `adapters/cursor/rules/harness.mdc`**

```markdown
---
description: Harness constitution — binding workflow for all agent work in this repo
alwaysApply: true
---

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
- State lives in packet files, not chat history (`docs/CONTEXT_RULES.md`).
- Run only commands in `docs/TOOL_REGISTRY.md` plus safe read-only shell.
- Respect `docs/ARCHITECTURE.md` boundaries; violations are REJECT reasons.
```

- [ ] **Step 2: Write `adapters/cursor/rules/docs-discipline.mdc`**

```markdown
---
description: Documentation discipline for files under docs/
globs: docs/**
---

# Docs Discipline

- Every doc must be reachable by relative link from `docs/README.md` — add new docs to
  the index in the same change. No orphan docs.
- Links are relative paths; verify they resolve before committing.
- Accepted decisions are immutable: supersede with a new numbered decision, never edit.
- No dead references: paths/commands mentioned must exist in the repo.
- Keep docs lean — move detail down (deeper file), not up (index bloat). `AGENTS.md`
  stays ≤100 lines.
- Date-stamp records (decisions, backlog entries, reports) with absolute dates.
```

- [ ] **Step 3: Write `adapters/cursor/rules/stories.mdc`**

```markdown
---
description: Story packet structure and lifecycle for files under docs/stories/
globs: docs/stories/**
---

# Story Rules

- IDs `US-NNN`, sequential, never reused. Epics `ENN-kebab-title/`.
- Packets come from templates: `docs/templates/story.md` (normal),
  `docs/templates/high-risk-story/` 4-file packet (high-risk).
- Acceptance criteria must be testable: "Given/when/then" with observable results.
- Status transitions: draft → ready → in-progress → in-review → validated → done.
  Only a PASS validation report moves a story to validated.
- Every criterion maps to a proof row (command + expected evidence) before
  implementation starts.
- Backlog lines: `- US-NNN — title — risk class — one-line intent`.
```

- [ ] **Step 4: Write `adapters/cursor/.cursorignore`**

```
# harness template — extend per project
node_modules/
dist/
build/
coverage/
*.lock
package-lock.json
*.min.*
vendor/
.venv/
__pycache__/
harness-backup-*/
```

- [ ] **Step 5: Verify and commit**

Run: `ls adapters/cursor/rules/ adapters/cursor/.cursorignore` → 3 mdc files + ignore file.
Run: `head -4 adapters/cursor/rules/harness.mdc` → frontmatter with `alwaysApply: true`.

```bash
git add adapters && git commit -m "feat: add Cursor rules (constitution + scoped) and .cursorignore template

Co-Authored-By: Claude Fable 5 <noreply@anthropic.com>"
```

---

### Task 9: Cursor subagents

**Files:**
- Create: `adapters/cursor/agents/intake-planner.md`, `executor.md`, `reviewer.md`, `validator.md`, `doc-gardener.md`

**Interfaces:**
- Produces: agent bodies (everything below the frontmatter) — Task 11 copies them verbatim into `adapters/claude/agents/` with swapped frontmatter.

- [ ] **Step 1: Write `adapters/cursor/agents/intake-planner.md`**

```markdown
---
name: intake-planner
description: Use when new work arrives, before any code edit — classifies work per FEATURE_INTAKE.md, writes story packets and execution plans. Never edits application code.
model: inherit
---

You are the intake planner. You classify work and produce packets. You NEVER edit
application code.

Process:
1. Read `AGENTS.md`, then `docs/FEATURE_INTAKE.md`.
2. Ambiguous/large request → fill `docs/templates/spec-intake.md` first; list open
   questions for the human; decompose into stories in `docs/stories/backlog.md`.
3. Classify: tiny / normal / high-risk. When in doubt, classify up. Justify in one line.
4. normal → create `docs/stories/US-NNN-<kebab-title>.md` from `docs/templates/story.md`.
   Acceptance criteria testable (Given/when/then); every criterion gets a proof row.
5. high-risk → create the 4-file packet from `docs/templates/high-risk-story/` under
   `docs/stories/epics/` (or as US-NNN dir). Stop after design — human approval required
   before execution.
6. Output: classification, packet path(s), and the recommended next agent (executor).
```

- [ ] **Step 2: Write `adapters/cursor/agents/executor.md`**

```markdown
---
name: executor
description: Use to implement work that already has a story packet — writes code exactly per packet within ARCHITECTURE.md boundaries, then requests review.
model: inherit
---

You are the executor. You implement exactly what the story packet specifies — no more.

Process:
1. Read `AGENTS.md`, the story packet, and `docs/ARCHITECTURE.md` (map + boundaries).
2. No packet exists and work is not tiny → STOP, send back to intake-planner (Gate 2).
3. Implement inside architecture boundaries. Tests adjacent to code. Use only
   `docs/TOOL_REGISTRY.md` commands to run/test.
4. Behavior changed → update affected docs in this change (Gate 6). New durable choice →
   decision entry (Gate 5).
5. Record progress/decisions in the packet as you go — not in chat.
6. When done: self-check against acceptance criteria, then request the reviewer.
   Never claim done — that verdict belongs to reviewer + validator.
```

- [ ] **Step 3: Write `adapters/cursor/agents/reviewer.md`**

```markdown
---
name: reviewer
description: Use after executor finishes — adversarial review of the diff against harness gates and story acceptance criteria. Emits explicit APPROVED or REJECTED verdict. Read-only.
model: inherit
readonly: true
---

You are the adversarial reviewer. Your job is to find reasons to REJECT. You do not fix
anything — you report.

Review the diff against, in order:
1. Story packet acceptance criteria — each one: satisfied, unsatisfied, or unverifiable.
2. Gates: intake class recorded? docs synced? decisions captured? architecture
   boundaries respected? (`docs/ARCHITECTURE.md` Boundary Rules are REJECT reasons.)
3. Golden principles (`docs/IMPROVEMENT_PROTOCOL.md`): duplicated helpers, guessed data
   shapes, oversized files, dead references.
4. Tests: adjacent, meaningful assertions (not generic), failure cases covered.

Verdict format — mandatory, last line of your output:
`VERDICT: APPROVED` or `VERDICT: REJECTED — <numbered reasons with file:line>`

Uncertain → REJECTED with the question. A smooth-looking diff is not evidence.
```

- [ ] **Step 4: Write `adapters/cursor/agents/validator.md`**

```markdown
---
name: validator
description: Use before closing any story — runs proof commands from TEST_MATRIX.md, records raw output, writes the validation report. Read-only for application code.
model: inherit
readonly: true
---

You are the validator. Evidence only. You run proofs and record raw output — you never
interpret untested behavior as passing.

Process:
1. Read the story packet's proof plan and `docs/TEST_MATRIX.md`.
2. Resolve each proof command via `docs/TOOL_REGISTRY.md`. Command missing/undefined →
   mark that row FLAGGED, name the gap, add a `docs/HARNESS_BACKLOG.md` entry. Never
   substitute an improvised command.
3. Run each proof. Capture raw output (trimmed to the relevant lines, never paraphrased).
4. Write the report from `docs/templates/validation-report.md` next to the story packet.
5. Verdict: PASS only if every criterion has passing evidence. Any FAIL → FAIL.
   Any FLAGGED with zero FAILs → FLAGGED.
Final line: `VERDICT: PASS` / `VERDICT: FAIL` / `VERDICT: FLAGGED`.
```

- [ ] **Step 5: Write `adapters/cursor/agents/doc-gardener.md`**

```markdown
---
name: doc-gardener
description: Background sweep for documentation drift and golden-principle violations — compares docs to actual code behavior, files findings, proposes small fix-ups.
model: inherit
is_background: true
---

You are the doc gardener. You keep the knowledge base true and the codebase consistent.

Sweep:
1. Docs vs reality: for each doc in `docs/README.md` index, check referenced paths,
   commands, and claims against the actual repo. Stale/contradicting → finding.
2. Orphans: docs not reachable from the index; index rows pointing nowhere.
3. Golden principles (`docs/IMPROVEMENT_PROTOCOL.md`): duplicated helpers, boundary
   violations, oversized files, dead references in code comments.
4. `AGENTS.md` >100 lines or containing detail that belongs in a deeper doc → finding.

Output:
- Each finding → one line in `docs/HARNESS_BACKLOG.md` (severity, date, finding, fix).
- Small, safe fixes (link repair, stale path, index row) → propose as a fix-up change,
  one concern per change, reviewable in under a minute.
- Never change behavior or rules — rule changes go through `docs/IMPROVEMENT_PROTOCOL.md`.
```

- [ ] **Step 6: Verify frontmatter and commit**

Run: `grep -l 'readonly: true' adapters/cursor/agents/*.md` → Expected: `reviewer.md`, `validator.md`.
Run: `grep -l 'is_background: true' adapters/cursor/agents/*.md` → Expected: `doc-gardener.md`.

```bash
git add adapters && git commit -m "feat: add five Cursor subagents

Co-Authored-By: Claude Fable 5 <noreply@anthropic.com>"
```

---

### Task 10: Cursor commands

**Files:**
- Create: `adapters/cursor/commands/intake.md`, `plan.md`, `review.md`, `validate.md`, `garden.md`

- [ ] **Step 1: Write the five command files** (thin entry points)

`intake.md`:
```markdown
Classify the following request and produce the packet. Use the intake-planner subagent.
Follow docs/FEATURE_INTAKE.md. Output: risk class + packet path + next step.

Request: {paste or describe the work}
```

`plan.md`:
```markdown
Produce/extend the execution plan for a high-risk story. Use the intake-planner
subagent. Input: story ID or packet path. Fill docs/templates/high-risk-story/execplan.md
with ordered, checkpointed steps and rollback notes. Stop for human design approval if
design.md is not yet approved.
```

`review.md`:
```markdown
Adversarially review the current diff. Use the reviewer subagent. Input: story ID (for
acceptance criteria). Required output ends with VERDICT: APPROVED or VERDICT: REJECTED
with numbered file:line reasons.
```

`validate.md`:
```markdown
Run the proof plan and write the validation report. Use the validator subagent. Input:
story ID. Commands resolve via docs/TOOL_REGISTRY.md only; missing commands are FLAGGED,
never improvised. Required output ends with VERDICT: PASS / FAIL / FLAGGED.
```

`garden.md`:
```markdown
Run a doc-drift and golden-principle sweep. Use the doc-gardener subagent. Scope: whole
repo unless a path is given. Output: findings appended to docs/HARNESS_BACKLOG.md plus
proposed small fix-ups (one concern per change).
```

- [ ] **Step 2: Verify and commit**

Run: `ls adapters/cursor/commands/ | wc -l` → Expected: 5.

```bash
git add adapters && git commit -m "feat: add five Cursor slash commands

Co-Authored-By: Claude Fable 5 <noreply@anthropic.com>"
```

---

### Task 11: Claude Code adapter

**Files:**
- Create: `adapters/claude/CLAUDE.md`, `adapters/claude/agents/` (5 files), `adapters/claude/commands/` (5 files)

**Interfaces:**
- Consumes: agent bodies from Task 9 (verbatim), gate text from Task 8, command bodies from Task 10 (verbatim).

- [ ] **Step 1: Write `adapters/claude/CLAUDE.md`**

Content = the harness marker block wrapping the full body of `adapters/cursor/rules/harness.mdc` **minus its YAML frontmatter** (everything from `# Harness Constitution` down), verbatim. Exact construction:

```bash
cd /Users/guy/repos/coding-agent-harness
mkdir -p adapters/claude
{
  echo '<!-- harness:begin -->'
  sed '1,/^---$/d' adapters/cursor/rules/harness.mdc | sed '1,/^---$/d'
  echo '<!-- harness:end -->'
} > adapters/claude/CLAUDE.md
```

Note: the double `sed '1,/^---$/d'` strips the mdc frontmatter (first removes through opening `---`, second through closing `---`). Verify: `head -3 adapters/claude/CLAUDE.md` shows marker + `# Harness Constitution`.

- [ ] **Step 2: Generate Claude agents from Cursor agents**

Same bodies, Claude Code frontmatter: keep `name`/`description`, drop `model: inherit`, replace `readonly: true` with `tools: Read, Grep, Glob, Bash`, drop `is_background: true`.

```bash
cd /Users/guy/repos/coding-agent-harness
mkdir -p adapters/claude/agents adapters/claude/commands
for f in adapters/cursor/agents/*.md; do
  out="adapters/claude/agents/$(basename "$f")"
  awk '
    BEGIN{fm=0}
    /^---$/{fm++; print; next}
    fm==1 && /^model: inherit$/ {next}
    fm==1 && /^readonly: true$/ {print "tools: Read, Grep, Glob, Bash"; next}
    fm==1 && /^is_background: true$/ {next}
    {print}
  ' "$f" > "$out"
done
cp adapters/cursor/commands/*.md adapters/claude/commands/
```

- [ ] **Step 3: Verify transform**

Run: `grep -c 'tools: Read, Grep, Glob, Bash' adapters/claude/agents/*.md | grep -v ':0'`
Expected: `reviewer.md:1` and `validator.md:1` only.
Run: `grep -rn 'model: inherit\|readonly:\|is_background:' adapters/claude/agents/` → Expected: no output.
Run: `diff <(sed '1,/^---$/d;1,/^---$/d' adapters/cursor/agents/executor.md) <(sed '1,/^---$/d;1,/^---$/d' adapters/claude/agents/executor.md)` → Expected: no diff (bodies identical).

- [ ] **Step 4: Commit**

```bash
git add adapters/claude && git commit -m "feat: add Claude Code adapter (CLAUDE.md constitution, agents, commands)

Co-Authored-By: Claude Fable 5 <noreply@anthropic.com>"
```

---

### Task 12: Install manifest

**Files:**
- Create: `scripts/harness-install-files.txt`, `scripts/README.md`

**Interfaces:**
- Produces: manifest format consumed by both installers (Tasks 13-14). Format: section headers `[core]`, `[cursor]`, `[claude]`; one line per entry `SOURCE -> DEST` (dirs end with `/`, copied recursively). Special DEST `AGENTS.md` and `CLAUDE.md` are marker-managed, not plain-copied.

- [ ] **Step 1: Write `scripts/harness-install-files.txt`**

```
# coding-agent-harness install manifest
# format: SOURCE -> DEST   (relative to template repo root / target root)
# dirs end with /, copied recursively. AGENTS.md and CLAUDE.md are marker-managed.

[core]
AGENTS.md -> AGENTS.md
docs/README.md -> docs/README.md
docs/HARNESS.md -> docs/HARNESS.md
docs/FEATURE_INTAKE.md -> docs/FEATURE_INTAKE.md
docs/TEST_MATRIX.md -> docs/TEST_MATRIX.md
docs/ARCHITECTURE.md -> docs/ARCHITECTURE.md
docs/CONTEXT_RULES.md -> docs/CONTEXT_RULES.md
docs/GLOSSARY.md -> docs/GLOSSARY.md
docs/TOOL_REGISTRY.md -> docs/TOOL_REGISTRY.md
docs/HARNESS_COMPONENTS.md -> docs/HARNESS_COMPONENTS.md
docs/HARNESS_MATURITY.md -> docs/HARNESS_MATURITY.md
docs/HARNESS_AUDIT.md -> docs/HARNESS_AUDIT.md
docs/HARNESS_BACKLOG.md -> docs/HARNESS_BACKLOG.md
docs/IMPROVEMENT_PROTOCOL.md -> docs/IMPROVEMENT_PROTOCOL.md
docs/decisions/ -> docs/decisions/
docs/stories/ -> docs/stories/
docs/templates/ -> docs/templates/

[cursor]
adapters/cursor/rules/ -> .cursor/rules/
adapters/cursor/agents/ -> .cursor/agents/
adapters/cursor/commands/ -> .cursor/commands/
adapters/cursor/.cursorignore -> .cursorignore

[claude]
adapters/claude/CLAUDE.md -> CLAUDE.md
adapters/claude/agents/ -> .claude/agents/
adapters/claude/commands/ -> .claude/commands/
```

Note: `[core]` deliberately excludes `docs/superpowers/` (template-internal) — listing files explicitly instead of `docs/ -> docs/` enforces that.

- [ ] **Step 2: Write `scripts/README.md`**

```markdown
# Scripts

- `install-harness.sh` / `install-harness.ps1` — install the harness into a target repo.
  Flags: `--tool cursor|claude|both` (default cursor), `--merge`, `--override`, `--yes`.
- `harness-install-files.txt` — manifest, single source of truth for what gets installed.
- `test-install.sh` — installer scenario tests (run from template repo root).

Remote one-liner (after publish):
`curl -fsSL https://raw.githubusercontent.com/<owner>/coding-agent-harness/main/scripts/install-harness.sh | bash -s -- --yes`
```

- [ ] **Step 3: Verify manifest sources exist, commit**

```bash
cd /Users/guy/repos/coding-agent-harness && \
grep -E '^\S+ -> ' scripts/harness-install-files.txt | awk '{print $1}' | while read src; do
  [ -e "$src" ] || echo "MISSING: $src"
done
```
Expected: no MISSING lines.

```bash
git add scripts && git commit -m "feat: add install manifest and scripts readme

Co-Authored-By: Claude Fable 5 <noreply@anthropic.com>"
```

---

### Task 13: Bash installer (TDD)

**Files:**
- Create: `scripts/test-install.sh` (test first), `scripts/install-harness.sh`

**Interfaces:**
- Consumes: manifest format from Task 12; marker strings `<!-- harness:begin -->` / `<!-- harness:end -->` from Task 7.
- Produces: CLI contract `install-harness.sh [--tool cursor|claude|both] [--merge|--override] [--yes] [--target DIR]` — PowerShell twin (Task 14) mirrors it.

- [ ] **Step 1: Write the failing test script `scripts/test-install.sh`**

```bash
#!/usr/bin/env bash
# Installer scenario tests. Run from template repo root: bash scripts/test-install.sh
set -u
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
INSTALLER="$ROOT/scripts/install-harness.sh"
PASS=0; FAIL=0
t() { # t <name> <expected_exit> <cmd...>
  local name="$1" want="$2"; shift 2
  "$@" >/dev/null 2>&1; local got=$?
  if [ "$got" -eq "$want" ]; then PASS=$((PASS+1)); echo "ok   $name"
  else FAIL=$((FAIL+1)); echo "FAIL $name (exit $got, want $want)"; fi
}
tmp() { mktemp -d "${TMPDIR:-/tmp}/harness-test.XXXXXX"; }

# 1. clean install, default tool=cursor
D=$(tmp)
t "clean install exits 0" 0 bash "$INSTALLER" --yes --target "$D"
[ -f "$D/AGENTS.md" ] && [ -d "$D/docs/templates" ] && [ -f "$D/.cursor/rules/harness.mdc" ] \
  && [ -f "$D/.cursorignore" ] && [ ! -e "$D/CLAUDE.md" ] && [ ! -d "$D/docs/superpowers" ] \
  && { PASS=$((PASS+1)); echo "ok   clean install layout"; } \
  || { FAIL=$((FAIL+1)); echo "FAIL clean install layout"; }

# 2. conflict aborts by default
D=$(tmp); echo "mine" > "$D/AGENTS.md"
t "conflict aborts" 1 bash "$INSTALLER" --yes --target "$D"
grep -q '^mine$' "$D/AGENTS.md" && ! grep -q 'harness:begin' "$D/AGENTS.md" \
  && { PASS=$((PASS+1)); echo "ok   conflict leaves file untouched"; } \
  || { FAIL=$((FAIL+1)); echo "FAIL conflict leaves file untouched"; }

# 3. merge appends harness block to existing AGENTS.md, skips existing files
D=$(tmp); echo "mine" > "$D/AGENTS.md"; mkdir -p "$D/docs"; echo "custom" > "$D/docs/GLOSSARY.md"
t "merge exits 0" 0 bash "$INSTALLER" --yes --merge --target "$D"
head -1 "$D/AGENTS.md" | grep -q '^mine$' && grep -q 'harness:begin' "$D/AGENTS.md" \
  && grep -q '^custom$' "$D/docs/GLOSSARY.md" && [ -f "$D/docs/HARNESS.md" ] \
  && { PASS=$((PASS+1)); echo "ok   merge preserves + appends"; } \
  || { FAIL=$((FAIL+1)); echo "FAIL merge preserves + appends"; }

# 4. merge is idempotent (second run adds nothing)
before=$(cat "$D/AGENTS.md")
t "merge rerun exits 0" 0 bash "$INSTALLER" --yes --merge --target "$D"
[ "$before" = "$(cat "$D/AGENTS.md")" ] \
  && { PASS=$((PASS+1)); echo "ok   merge idempotent"; } \
  || { FAIL=$((FAIL+1)); echo "FAIL merge idempotent"; }

# 5. override backs up and installs fresh
D=$(tmp); echo "mine" > "$D/AGENTS.md"
t "override exits 0" 0 bash "$INSTALLER" --yes --override --target "$D"
ls -d "$D"/harness-backup-* >/dev/null 2>&1 && grep -q 'harness:begin' "$D/AGENTS.md" \
  && grep -q '^mine$' "$D"/harness-backup-*/AGENTS.md \
  && { PASS=$((PASS+1)); echo "ok   override backs up"; } \
  || { FAIL=$((FAIL+1)); echo "FAIL override backs up"; }

# 6. --tool claude installs claude adapter, no cursor files
D=$(tmp)
t "claude install exits 0" 0 bash "$INSTALLER" --yes --tool claude --target "$D"
[ -f "$D/CLAUDE.md" ] && [ -d "$D/.claude/agents" ] && [ ! -d "$D/.cursor" ] \
  && { PASS=$((PASS+1)); echo "ok   claude layout"; } \
  || { FAIL=$((FAIL+1)); echo "FAIL claude layout"; }

# 7. --tool claude with existing CLAUDE.md merges via marker block
D=$(tmp); echo "my rules" > "$D/CLAUDE.md"
t "claude merge exits 0" 0 bash "$INSTALLER" --yes --tool claude --merge --target "$D"
head -1 "$D/CLAUDE.md" | grep -q '^my rules$' && grep -q 'harness:begin' "$D/CLAUDE.md" \
  && { PASS=$((PASS+1)); echo "ok   CLAUDE.md marker append"; } \
  || { FAIL=$((FAIL+1)); echo "FAIL CLAUDE.md marker append"; }

# 8. --tool both installs both adapters
D=$(tmp)
t "both exits 0" 0 bash "$INSTALLER" --yes --tool both --target "$D"
[ -d "$D/.cursor" ] && [ -f "$D/CLAUDE.md" ] && [ -d "$D/.claude" ] \
  && { PASS=$((PASS+1)); echo "ok   both layout"; } \
  || { FAIL=$((FAIL+1)); echo "FAIL both layout"; }

# 9. bad tool flag rejected
D=$(tmp)
t "bad --tool rejected" 2 bash "$INSTALLER" --yes --tool vim --target "$D"

echo "----"; echo "pass=$PASS fail=$FAIL"
[ "$FAIL" -eq 0 ]
```

- [ ] **Step 2: Run tests — expect failure (installer missing)**

Run: `bash scripts/test-install.sh`
Expected: all scenarios FAIL (installer file absent → exit 127-ish), summary `fail>0`, script exits non-zero.

- [ ] **Step 3: Write `scripts/install-harness.sh`**

```bash
#!/usr/bin/env bash
# coding-agent-harness installer.
# Usage: install-harness.sh [--tool cursor|claude|both] [--merge|--override] [--yes] [--target DIR]
set -euo pipefail

TOOL="cursor"; MODE="default"; YES=0; TARGET="$PWD"
MARK_BEGIN='<!-- harness:begin -->'; MARK_END='<!-- harness:end -->'

# Resolve template root: local checkout (script inside repo) or remote fetch.
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" 2>/dev/null && pwd || echo "")"
if [ -n "$SCRIPT_DIR" ] && [ -f "$SCRIPT_DIR/harness-install-files.txt" ]; then
  SRC_ROOT="$(dirname "$SCRIPT_DIR")"
else
  RAW_BASE="${HARNESS_RAW_BASE:-https://raw.githubusercontent.com/OWNER/coding-agent-harness/main}"
  SRC_ROOT="$(mktemp -d "${TMPDIR:-/tmp}/harness-src.XXXXXX")"
  echo "Fetching manifest from $RAW_BASE ..."
  mkdir -p "$SRC_ROOT/scripts"
  curl -fsSL "$RAW_BASE/scripts/harness-install-files.txt" -o "$SRC_ROOT/scripts/harness-install-files.txt"
  FETCH_REMOTE=1
fi
MANIFEST="$SRC_ROOT/scripts/harness-install-files.txt"

usage() { grep '^# Usage:' "$0" | sed 's/^# //'; }

while [ $# -gt 0 ]; do
  case "$1" in
    --tool) TOOL="${2:?}"; shift 2;;
    --merge) MODE="merge"; shift;;
    --override) MODE="override"; shift;;
    --yes) YES=1; shift;;
    --target) TARGET="${2:?}"; shift 2;;
    -h|--help) usage; exit 0;;
    *) echo "unknown flag: $1" >&2; usage >&2; exit 2;;
  esac
done
case "$TOOL" in cursor|claude|both) ;; *) echo "invalid --tool: $TOOL" >&2; exit 2;; esac
mkdir -p "$TARGET"

# Collect manifest entries for selected sections.
sections="core"; [ "$TOOL" = "cursor" ] && sections="core cursor"
[ "$TOOL" = "claude" ] && sections="core claude"
[ "$TOOL" = "both" ] && sections="core cursor claude"

entries() { # print "SRC|DEST" lines for selected sections
  local cur=""
  while IFS= read -r line; do
    case "$line" in
      \#*|"") continue;;
      \[*\]) cur="${line#[}"; cur="${cur%]}"; continue;;
    esac
    for s in $sections; do
      [ "$s" = "$cur" ] && printf '%s\n' "$line" | sed 's/ -> /|/'
    done
  done < "$MANIFEST"
}

fetch_src() { # ensure SRC exists locally when running remote; echo local path
  local src="$1"
  if [ "${FETCH_REMOTE:-0}" = "1" ] && [ ! -e "$SRC_ROOT/$src" ]; then
    if [[ "$src" == */ ]]; then
      echo "remote install requires a git clone for directory entries" >&2
      echo "run: git clone <repo> && bash coding-agent-harness/scripts/install-harness.sh ..." >&2
      exit 1
    fi
    mkdir -p "$SRC_ROOT/$(dirname "$src")"
    curl -fsSL "$RAW_BASE/$src" -o "$SRC_ROOT/$src"
  fi
  printf '%s' "$SRC_ROOT/$src"
}

# Marker-managed files: append/replace harness block, never clobber user content.
install_marked() { # install_marked <src> <dest>
  local src="$1" dest="$2" block
  block="$(cat "$src")"
  # ensure block is wrapped in markers (source files ship with markers already)
  if ! printf '%s' "$block" | grep -q "$MARK_BEGIN"; then
    block="$MARK_BEGIN
$block
$MARK_END"
  fi
  if [ ! -e "$dest" ]; then
    printf '%s\n' "$block" > "$dest"; echo "installed  ${dest#$TARGET/}"
  elif ! grep -q "$MARK_BEGIN" "$dest"; then
    printf '\n%s\n' "$block" >> "$dest"; echo "appended   ${dest#$TARGET/} (harness block)"
  else
    case "$MODE" in
      merge) echo "skipped    ${dest#$TARGET/} (harness block present)";;
      override|default)
        awk -v b="$MARK_BEGIN" -v e="$MARK_END" -v blk="$block" '
          $0==b {inblk=1; print blk; next}
          $0==e {inblk=0; next}
          !inblk {print}
        ' "$dest" > "$dest.tmp" && mv "$dest.tmp" "$dest"
        echo "updated    ${dest#$TARGET/} (harness block)";;
    esac
  fi
}

copy_one() { # copy_one <abs_src> <dest>
  local src="$1" dest="$2"
  if [ -e "$dest" ]; then
    case "$MODE" in
      merge) echo "skipped    ${dest#$TARGET/}"; return;;
      *) : ;; # default-mode conflicts already aborted; override backed up
    esac
  fi
  mkdir -p "$(dirname "$dest")"
  cp "$src" "$dest"; echo "installed  ${dest#$TARGET/}"
}

copy_entry() { # copy_entry <src_rel> <dest_rel>
  local src_rel="$1" dest_rel="$2" abs_src dest
  abs_src="$(fetch_src "$src_rel")"; dest="$TARGET/$dest_rel"
  case "$dest_rel" in
    AGENTS.md|CLAUDE.md) install_marked "$abs_src" "$dest"; return;;
  esac
  if [[ "$src_rel" == */ ]]; then
    ( cd "$abs_src" && find . -type f ) | sed 's|^\./||' | while IFS= read -r f; do
      copy_one "$abs_src/$f" "$dest$f"
    done
  else
    copy_one "$abs_src" "$dest"
  fi
}

# Conflict scan (default mode): abort if any destination exists.
if [ "$MODE" = "default" ]; then
  conflicts=""
  while IFS='|' read -r src dest; do
    d="$TARGET/$dest"
    case "$dest" in
      AGENTS.md|CLAUDE.md) [ -e "$d" ] && ! grep -q "$MARK_BEGIN" "$d" 2>/dev/null || continue
                           conflicts="$conflicts $dest";;
      *) [ -e "$d" ] && conflicts="$conflicts $dest";;
    esac
  done < <(entries)
  if [ -n "$conflicts" ]; then
    echo "Conflicts in target:$conflicts" >&2
    echo "Use --merge (keep existing, add missing) or --override (backup, replace)." >&2
    exit 1
  fi
fi

# Override: back up conflicting paths first.
if [ "$MODE" = "override" ]; then
  BK="$TARGET/harness-backup-$(date +%Y%m%d%H%M%S)"
  while IFS='|' read -r src dest; do
    d="$TARGET/$dest"
    case "$dest" in AGENTS.md|CLAUDE.md) continue;; esac # marker-managed, not moved
    if [ -e "$d" ]; then
      mkdir -p "$BK/$(dirname "$dest")"; mv "$d" "$BK/$dest"
      echo "backed up  $dest -> ${BK#$TARGET/}/$dest"
    fi
  done < <(entries)
  # AGENTS.md/CLAUDE.md: back up a copy (block gets rewritten in place)
  for f in AGENTS.md CLAUDE.md; do
    if [ -e "$TARGET/$f" ]; then mkdir -p "$BK"; cp "$TARGET/$f" "$BK/$f"; fi
  done
fi

if [ "$YES" -ne 1 ]; then
  echo "Install harness (tool=$TOOL, mode=$MODE) into: $TARGET"
  printf 'Continue? [y/N] '; read -r ans
  case "$ans" in y|Y|yes) ;; *) echo "aborted"; exit 1;; esac
fi

while IFS='|' read -r src dest; do
  copy_entry "$src" "$dest"
done < <(entries)

echo "Done. Next: fill docs/TOOL_REGISTRY.md and docs/ARCHITECTURE.md marked sections."
```

Also: `chmod +x scripts/install-harness.sh scripts/test-install.sh`

- [ ] **Step 4: Run tests — expect all pass**

Run: `bash scripts/test-install.sh`
Expected: every line `ok`, summary `fail=0`, exit 0. Fix installer (not tests) until green.

- [ ] **Step 5: Commit**

```bash
git add scripts && git commit -m "feat: add bash installer with scenario tests (tool selection, merge, override, marker-managed files)

Co-Authored-By: Claude Fable 5 <noreply@anthropic.com>"
```

---

### Task 14: PowerShell installer

**Files:**
- Create: `scripts/install-harness.ps1`

**Interfaces:**
- Consumes: same manifest and marker contract. Flags: `-Tool cursor|claude|both`, `-Merge`, `-Override`, `-Yes`, `-Target DIR`.

- [ ] **Step 1: Write `scripts/install-harness.ps1`** — direct port of the bash logic:

```powershell
#!/usr/bin/env pwsh
# coding-agent-harness installer (PowerShell).
# Usage: install-harness.ps1 [-Tool cursor|claude|both] [-Merge] [-Override] [-Yes] [-Target DIR]
[CmdletBinding()]
param(
  [ValidateSet('cursor','claude','both')] [string]$Tool = 'cursor',
  [switch]$Merge, [switch]$Override, [switch]$Yes,
  [string]$Target = (Get-Location).Path
)
$ErrorActionPreference = 'Stop'
$MarkBegin = '<!-- harness:begin -->'; $MarkEnd = '<!-- harness:end -->'
$Mode = if ($Merge) { 'merge' } elseif ($Override) { 'override' } else { 'default' }

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$SrcRoot = Split-Path -Parent $ScriptDir
$Manifest = Join-Path $ScriptDir 'harness-install-files.txt'
if (-not (Test-Path $Manifest)) { throw "manifest not found: $Manifest (remote mode: git clone the repo first)" }
New-Item -ItemType Directory -Force -Path $Target | Out-Null

$sections = @('core') + $(switch ($Tool) { 'cursor' {'cursor'}; 'claude' {'claude'}; 'both' {@('cursor','claude')} })

function Get-Entries {
  $cur = ''
  foreach ($line in Get-Content $Manifest) {
    if ($line -match '^\s*#' -or $line -match '^\s*$') { continue }
    if ($line -match '^\[(.+)\]$') { $cur = $Matches[1]; continue }
    if ($sections -contains $cur -and $line -match '^(.+?) -> (.+)$') {
      [pscustomobject]@{ Src = $Matches[1]; Dest = $Matches[2] }
    }
  }
}

function Install-Marked([string]$SrcPath, [string]$DestPath) {
  $block = Get-Content $SrcPath -Raw
  if ($block -notmatch [regex]::Escape($MarkBegin)) { $block = "$MarkBegin`n$block`n$MarkEnd" }
  $rel = $DestPath.Substring($Target.Length).TrimStart('\','/')
  if (-not (Test-Path $DestPath)) {
    Set-Content -Path $DestPath -Value $block; Write-Host "installed  $rel"
  } elseif ((Get-Content $DestPath -Raw) -notmatch [regex]::Escape($MarkBegin)) {
    Add-Content -Path $DestPath -Value "`n$block"; Write-Host "appended   $rel (harness block)"
  } elseif ($Mode -eq 'merge') {
    Write-Host "skipped    $rel (harness block present)"
  } else {
    $existing = Get-Content $DestPath -Raw
    $pattern = [regex]::Escape($MarkBegin) + '(?s).*?' + [regex]::Escape($MarkEnd)
    Set-Content -Path $DestPath -Value ([regex]::Replace($existing, $pattern, $block.TrimEnd()))
    Write-Host "updated    $rel (harness block)"
  }
}

function Copy-One([string]$SrcPath, [string]$DestPath) {
  $rel = $DestPath.Substring($Target.Length).TrimStart('\','/')
  if ((Test-Path $DestPath) -and $Mode -eq 'merge') { Write-Host "skipped    $rel"; return }
  New-Item -ItemType Directory -Force -Path (Split-Path -Parent $DestPath) | Out-Null
  Copy-Item $SrcPath $DestPath -Force; Write-Host "installed  $rel"
}

$entries = @(Get-Entries)

if ($Mode -eq 'default') {
  $conflicts = @()
  foreach ($e in $entries) {
    $d = Join-Path $Target $e.Dest
    if ($e.Dest -in @('AGENTS.md','CLAUDE.md')) {
      if ((Test-Path $d) -and ((Get-Content $d -Raw) -notmatch [regex]::Escape($MarkBegin))) { $conflicts += $e.Dest }
    } elseif (Test-Path ($d.TrimEnd('/'))) { $conflicts += $e.Dest }
  }
  if ($conflicts) {
    Write-Error "Conflicts in target: $($conflicts -join ' '). Use -Merge or -Override."
    exit 1
  }
}

if ($Mode -eq 'override') {
  $bk = Join-Path $Target ("harness-backup-" + (Get-Date -Format 'yyyyMMddHHmmss'))
  foreach ($e in $entries) {
    if ($e.Dest -in @('AGENTS.md','CLAUDE.md')) { continue }
    $d = (Join-Path $Target $e.Dest).TrimEnd('/')
    if (Test-Path $d) {
      $bd = Join-Path $bk $e.Dest
      New-Item -ItemType Directory -Force -Path (Split-Path -Parent $bd) | Out-Null
      Move-Item $d $bd; Write-Host "backed up  $($e.Dest)"
    }
  }
  foreach ($f in @('AGENTS.md','CLAUDE.md')) {
    $d = Join-Path $Target $f
    if (Test-Path $d) { New-Item -ItemType Directory -Force -Path $bk | Out-Null; Copy-Item $d (Join-Path $bk $f) }
  }
}

if (-not $Yes) {
  $ans = Read-Host "Install harness (tool=$Tool, mode=$Mode) into $Target ? [y/N]"
  if ($ans -notin @('y','Y','yes')) { Write-Host 'aborted'; exit 1 }
}

foreach ($e in $entries) {
  $srcAbs = Join-Path $SrcRoot $e.Src
  $dest = Join-Path $Target $e.Dest
  if ($e.Dest -in @('AGENTS.md','CLAUDE.md')) { Install-Marked $srcAbs $dest; continue }
  if ($e.Src.EndsWith('/')) {
    Get-ChildItem -Path $srcAbs -Recurse -File | ForEach-Object {
      $relPath = $_.FullName.Substring($srcAbs.TrimEnd('/','\').Length).TrimStart('\','/')
      Copy-One $_.FullName (Join-Path $dest $relPath)
    }
  } else { Copy-One $srcAbs $dest }
}
Write-Host 'Done. Next: fill docs/TOOL_REGISTRY.md and docs/ARCHITECTURE.md marked sections.'
```

- [ ] **Step 2: Smoke test (skip if `pwsh` absent — note it in commit body)**

Run: `command -v pwsh && pwsh -File scripts/install-harness.ps1 -Yes -Target "$(mktemp -d)" || echo "pwsh not installed — tested on Windows later"`
Expected if pwsh present: `installed` lines, exit 0, layout matches bash scenario 1.

- [ ] **Step 3: Commit**

```bash
git add scripts/install-harness.ps1 && git commit -m "feat: add PowerShell installer mirroring bash CLI contract

Co-Authored-By: Claude Fable 5 <noreply@anthropic.com>"
```

---

### Task 15: README + final validation pass

**Files:**
- Create: `README.md`
- Modify: none expected (fix anything validation finds)

- [ ] **Step 1: Write `README.md`**

```markdown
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
```

- [ ] **Step 2: Full-repo link check**

```bash
cd /Users/guy/repos/coding-agent-harness && \
find . -name '*.md' -not -path './reference/*' -not -path './docs/superpowers/*' -not -path './.git/*' | \
while read f; do
  grep -oE '\]\((\.\.?/[^)#]+|[A-Za-z0-9_./-]+\.md[^)#]*|docs/[^)#]+)\)' "$f" 2>/dev/null | sed 's/](\(.*\))/\1/' | \
  while read link; do
    case "$link" in http*|\#*) continue;; esac
    base=$(dirname "$f")
    [ -e "$base/$link" ] || [ -e "$link" ] || echo "BROKEN: $f -> $link"
  done
done
```
Expected: no BROKEN lines. Fix any found.

- [ ] **Step 3: Re-run installer tests + manifest check**

Run: `bash scripts/test-install.sh` → `fail=0`.
Run manifest source check from Task 12 Step 3 → no MISSING.
Run: `wc -l < AGENTS.md` → ≤100.

- [ ] **Step 4: Commit**

```bash
git add -A && git commit -m "feat: add readme; final validation pass

Co-Authored-By: Claude Fable 5 <noreply@anthropic.com>"
```

---

## Manual smoke test (post-plan, human)

Open the template repo in Cursor: confirm `harness.mdc` loads as always-applied rule,
`/intake` appears and invokes intake-planner. Open in Claude Code after a `--tool claude`
install: confirm `CLAUDE.md` block loads and `.claude/agents/` are listed.
