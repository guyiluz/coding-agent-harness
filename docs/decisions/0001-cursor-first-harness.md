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
