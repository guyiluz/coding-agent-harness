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
