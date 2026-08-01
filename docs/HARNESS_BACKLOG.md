# Harness Backlog

Improvement ideas and audit findings for the harness itself (not product work — product
work goes to `stories/backlog.md`).

Format: `- [severity] YYYY-MM-DD — finding — proposed fix — status`

## Open

- [debt] 2026-07-11 — v1 gates are prompt-level only — v2: mechanical enforcement
  (harness-check script, CI gate, remediation-injecting lints) — planned
- [debt] 2026-07-13 — install-harness.ps1 never executed (no pwsh on build host) — smoke-run on a pwsh machine — open
- [nice] 2026-07-13 — RAW_BASE placeholder OWNER in install-harness.sh must be filled at publish time — fixed 2026-08-01: set to `guyiluz`, and branch corrected `main` → `master` (the repo's actual default; `main` returned 404 on the manifest, so remote mode failed even with the owner filled in). Same `<owner>` placeholder also fixed in README.md and scripts/README.md

## Done

- [debt] 2026-07-13 — awk -v blk backslash-interpolation / newline hazard in install-harness.sh marker update — fixed 2026-07-13: rewrote update path to write block to a temp file and feed it via awk getline; ps1 twin fixed via MatchEvaluator to avoid .NET regex $-sequence substitution; scenario 10 hardened to assert actual content rewrite (corruption→restore + user-line preservation + marker counts)
