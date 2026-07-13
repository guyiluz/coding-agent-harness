# Stories

Story packets and backlog. IDs: `US-NNN`, sequential, never reused.

- `backlog.md` — unstarted stories, one line each
- `US-NNN-kebab-title.md` — normal-risk packets (template: `../templates/story.md`)
- `epics/ENN-kebab-title/` — grouped stories; high-risk packets live as
  `US-NNN-title/{overview,design,execplan,validation}.md` (templates: `../templates/high-risk-story/`)

Status lives inside each packet. A story closes only with a PASS validation report.
