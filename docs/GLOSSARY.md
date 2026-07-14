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
