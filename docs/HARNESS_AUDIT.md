# Harness Audit

Periodic health check. Run quarterly or after any harness change.

## Checklist

- [ ] `AGENTS.md` ≤100 lines; every link resolves
- [ ] Every `docs/*.md` reachable from `AGENTS.md` (directly or via the `docs/README.md` index); no orphan docs
- [ ] ARCHITECTURE.md Project Map matches the actual tree (spot-check 3 paths)
- [ ] TOOL_REGISTRY.md commands actually run (execute each once)
- [ ] Last 5 merged changes: risk class recorded? packet exists for normal+? validation report for closures?
- [ ] Decisions: any architectural choice in last 5 changes missing a decisions/ entry?
- [ ] Stale docs: grep docs/ for paths/commands that no longer exist
- [ ] Templates unmodified drift: diff against harness source if installed from template

## Output

File findings as entries in HARNESS_BACKLOG.md with severity (blocker / debt / nice).
Update the maturity level record.
