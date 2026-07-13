# Harness Backlog

Improvement ideas and audit findings for the harness itself (not product work — product
work goes to `stories/backlog.md`).

Format: `- [severity] YYYY-MM-DD — finding — proposed fix — status`

## Open

- [debt] 2026-07-11 — v1 gates are prompt-level only — v2: mechanical enforcement
  (harness-check script, CI gate, remediation-injecting lints) — planned
- [debt] 2026-07-13 — awk -v blk backslash-interpolation hazard in install-harness.sh marker update — replace with file-based awk input — open
- [debt] 2026-07-13 — install-harness.ps1 never executed (no pwsh on build host) — smoke-run on a pwsh machine — open
- [nice] 2026-07-13 — RAW_BASE placeholder OWNER in install-harness.sh must be filled at publish time — open

## Done

(none yet)
