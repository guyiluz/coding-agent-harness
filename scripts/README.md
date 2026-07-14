# Scripts

- `install-harness.sh` / `install-harness.ps1` — install the harness into a target repo.
  Flags: `--tool cursor|claude|both` (default cursor), `--merge`, `--override`, `--yes`.
- `harness-install-files.txt` — manifest, single source of truth for what gets installed.
- `test-install.sh` — installer scenario tests (run from template repo root).

Remote one-liner (after publish):
`curl -fsSL https://raw.githubusercontent.com/<owner>/coding-agent-harness/main/scripts/install-harness.sh | bash -s -- --yes`
