Run a doc-drift and golden-principle sweep. Use the doc-gardener subagent. Scope: if a
path is given, sweep that path; otherwise sweep the files touched in the current diff
(uncommitted changes, or the branch diff vs the base branch if the tree is clean); say
"whole repo" for a full sweep. Output: findings appended to docs/HARNESS_BACKLOG.md plus
proposed small fix-ups (one concern per change).
