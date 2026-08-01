# Scripts

- `install-harness.sh` / `install-harness.ps1` — install the harness into a target repo.
  Flags: `--tool cursor|claude|both` (default cursor), `--merge`, `--override`, `--yes`.
- `harness-install-files.txt` — manifest, single source of truth for what gets installed.
- `test-install.sh` — installer scenario tests (run from template repo root).

Install from a clone (the supported path):

```bash
git clone https://github.com/guyiluz/coding-agent-harness /tmp/cah
bash /tmp/cah/scripts/install-harness.sh --tool both --merge --yes
```

A `curl | bash` one-liner cannot do a full install: the manifest contains directory
entries (`docs/decisions/`, `docs/templates/`, `.claude/agents/`, ...) and raw.githubusercontent
serves single files only. The installer detects this up front and aborts before touching
the target rather than installing a partial harness.
