# Tool Registry

Single place where this project declares the commands agents may run. One obvious
command per action. Filled on install; keys below are the standard contract that
TEST_MATRIX.md and the validator reference.

| Key | Command | Notes |
|---|---|---|
| `run:dev` | _fill on install_ | start app locally |
| `test:unit` | _fill on install_ | unit suite |
| `test:integration` | _fill on install_ | integration suite (delete row if N/A) |
| `test:e2e` | _fill on install_ | end-to-end suite (delete row if N/A) |
| `lint` | _fill on install_ | lint + format check |
| `build` | _fill on install_ | production build |

## Rules

- Agents run only commands listed here plus universally safe read-only shell.
- A needed-but-missing key is a FLAGGED condition (see TEST_MATRIX.md) and a
  HARNESS_BACKLOG.md entry — agents do not improvise substitutes.
- New tooling lands here in the same change that introduces it (doc sync gate).
