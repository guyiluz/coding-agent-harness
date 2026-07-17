# Self-Improving Subagents — Design Spec

**Date:** 2026-07-17
**Status:** Approved by user (brainstorming session)
**Depends on:** v1 harness (merged to master)

## Goal

Give the harness a feedback loop: agent failures observed during real stories become
durable, per-agent lessons that future runs read and apply. Approach A — minimal
lessons loop, pure config, no metrics or promotion machinery.

## Decisions (from brainstorming)

- **Signals:** all three — reviewer REJECTED reasons, validator FAIL/FLAGGED causes,
  human corrections (PR comments / chat during the story).
- **Mechanism:** append-only lessons file per agent; agent prompts stay stable and
  load lessons at run start. No direct prompt rewrites.
- **Capture:** new `coach` subagent invoked via `/retro` at story close. Proposal-only;
  human approves (Gate 7 applies).
- **Scope:** local to each installed repo. Template ships empty lessons files.
  Upstreaming a universal lesson to the template is manual.

## Components

### 1. Lessons store — `docs/lessons/`

Five files: `intake-planner.md`, `executor.md`, `reviewer.md`, `validator.md`,
`doc-gardener.md`. Each ships as header + format line + empty list.

Lesson line format:

```
- YYYY-MM-DD [source: US-NNN review|validation|human] one-sentence lesson
```

Rules:
- One sentence per lesson, actionable, addressed to the agent ("Check X before Y").
- Cap ~30 lessons per file. Over cap → coach distills: merge duplicates, generalize
  near-duplicates, drop lessons made obsolete by rule changes.
- Indexed from `docs/README.md` (satisfies the AGENTS.md reachability rule).
- The coach itself has no lessons file (nobody reviews the reviewer of reviewers — YAGNI).

### 2. Coach subagent (6th agent, both adapters)

Frontmatter:
- Cursor: `model: composer-2`, `readonly: true` is NOT set (must write docs/lessons/)
  — body constrains writes to `docs/lessons/` only.
- Claude Code: `model: sonnet`, tools unrestricted (same body constraint).
- Bodies byte-identical between adapters (ADR 0001).

Body process:
1. Input: story ID. Read the story packet, reviewer verdict history, validation
   report(s), and any human corrections visible in the story/PR record.
2. For each failure or correction, identify the RESPONSIBLE agent (whose behavior,
   changed earlier, would have prevented it).
3. Write at most one lesson per distinct failure pattern to that agent's
   `docs/lessons/<agent>.md`. Skip one-off noise — a lesson must plausibly recur.
4. If a file exceeds ~30 lessons, distill it in the same change.
5. If the same lesson keeps recurring across stories, do NOT re-append — escalate:
   flag it as a candidate rule change per `docs/IMPROVEMENT_PROTOCOL.md`.
6. Never edit agent prompt files, rules, or application code. Lessons files only.
7. Output: summary of lessons added/distilled/escalated. Proposal-only — human
   approves the change before merge.

### 3. `/retro` command (7th command, both adapters)

Thin entry point: input story ID, or no input → most recently closed story. Invokes
the coach subagent per its process. Suggested cadence noted in command text: run at
story close.

### 4. Agent prompt hook

Each of the five worker agents' bodies gets one line early in its process section:

> Before starting, read `docs/lessons/<agent-name>.md` and apply its lessons.

Bodies stay adapter-identical after the edit.

### 5. Docs updates

- `docs/README.md` — index row for `lessons/`.
- `docs/IMPROVEMENT_PROTOCOL.md` — new "Lessons" section: lessons are the tactical
  layer (per-agent behavior); a recurring lesson that implicates a gate or rule
  escalates to the existing rule-change process. Coach escalation path defined there.
- `docs/HARNESS.md` — coach row in the roles table; retro step noted after the loop.
- `docs/HARNESS_COMPONENTS.md` — lessons store + coach + /retro rows.
- `AGENTS.md` — coach in subagent table, `/retro` in command list (file stays ≤100
  lines; currently 50).
- Manifest `scripts/harness-install-files.txt` — `docs/lessons/ -> docs/lessons/`
  under `[core]` (dir copy picks up the five files).

## Non-goals (YAGNI)

- No confirmation counting, effectiveness metrics, or lesson scoring.
- No automatic promotion of lessons into agent prompt bodies.
- No auto-upstreaming to the template repo.
- No coach lessons file.
- No hook/CI automation of /retro (v2, alongside mechanical enforcement).

## Error handling

- Story record missing/incomplete → coach reports what it could not read and writes
  only evidenced lessons; never invents failures.
- Lessons file missing (partial install) → coach creates it from the standard header.

## Testing / validation

- Installer scenario: fresh install contains `docs/lessons/` with 5 files (extend
  test-install.sh layout assertion).
- Parity check: coach bodies identical across adapters; worker-agent bodies still
  identical after the lessons-hook line.
- Link check: lessons files reachable from docs/README.md.
- AGENTS.md line count ≤100.

## Build order

1. `docs/lessons/` five files + docs/README.md index row
2. Coach agent (cursor) + lessons-hook line in five worker agents (cursor)
3. Claude adapter regeneration for the six agents (same transform as v1)
4. `/retro` command both adapters
5. Docs updates (IMPROVEMENT_PROTOCOL, HARNESS, HARNESS_COMPONENTS, AGENTS.md)
6. Manifest entry + test-install.sh layout assertion
7. Validation pass (tests, parity, links, line count)
