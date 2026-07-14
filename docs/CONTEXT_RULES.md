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
