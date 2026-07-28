# Commit Convention

Conventional Commits, plus two trailers the harness depends on.

```
fix(reader): bound the page size instead of slicing after the read

The paged read pulled the whole range before trimming, so latency
tracked total row count rather than page size.

Fixes: a1b2c3d
Arm: harness
```

They answer different questions, and neither is useful alone:

| Trailer | Question | On which commits |
|---|---|---|
| `Fixes: <sha>` | which commit shipped this defect | `fix` `hotfix` `revert` |
| `Arm: <arm>` | which workflow produced this commit | `feat` `fix` `hotfix` `perf` `refactor` `revert` |

## Fixes — where the defect came from

Point at the commit that *introduced* the defect, never at the fix itself.

| Value | When |
|---|---|
| `Fixes: <sha>` | normal |
| `Fixes: <sha>, <sha>` | the defect needed several commits to exist |
| `Fixes: unknown` | no traceable origin (external regression, config drift, pre-history) |

Shas are validated: 7+ hex chars, and the commit must exist here. `unknown` passes but
is counted — it is a hole in the dataset, not a shortcut.

```
git log -S'<the broken line>' -- <file>
git blame -L <line>,<line> HEAD~1 -- <file>
```

## Arm — which workflow produced it

Assigned once per branch, **by coin flip**, before the first commit:

```
.githooks/arm flip        # -> feat/us-014-validator -> harness
```

The hook then stamps `Arm:` onto every behaviour-changing commit on that branch. One
command per story, not one line per commit. `.githooks/arm list` shows every assignment.

| Value | When |
|---|---|
| `harness` | full harness workflow — packet, reviewer, validator |
| `baseline` | acceptance criteria written up front, then implemented directly |
| `unassigned` | outside any story; excluded from the comparison |

**Both arms write acceptance criteria up front.** Otherwise the comparison measures how
much thought went into the intake, not what the harness did with it.

**Flip, don't choose.** Picking the arm by how risky the work feels loads the hard
stories onto one side. That single habit is enough to invert the result.

## Why

Without `Fixes:`, the only defect signal is "how many commits say `fix:`" — which counts
repairs rather than defects and drifts with how much docs work happened that week.
Reconstructing the link afterwards from `git blame` (the SZZ heuristic) is a guess that
every refactor degrades.

Without `Arm:`, you learn which commits shipped bugs but not which workflow produced
them — a drug trial that records who got sick and forgets who got the drug.

Together they answer the actual question:

```
                 feat commits   later repaired   rate
  harness             62              7          11.3%
  baseline            58             14          24.1%
```

Two lines. Unreachable without both trailers, and not reconstructible after the fact.

## Enforcement

`.githooks/commit-msg` blocks non-conforming commits.

**Standalone repos** — the installer wires this:

```
git config core.hooksPath .githooks
```

**Repos using [pre-commit](https://pre-commit.com)** — `core.hooksPath` conflicts with it.
Wire the same script through the framework instead:

```yaml
  - repo: local
    hooks:
      - id: fix-attribution
        name: "commits carry Fixes:/Arm: trailers"
        entry: .githooks/commit-msg
        language: script
        stages: [commit-msg]
```

then `pre-commit install --hook-type commit-msg`.

Hook wiring lives in `.git/`, which is not cloned. **Every new clone must run the install
step again** or it silently records nothing.

`git commit --no-verify` bypasses everything. Agents may not use it.

## Reading the data

```
scripts/defect-rate.sh [window_days]     # default 30

arm         commits   induced     rate
harness           4         0     0.0%
baseline          2         1    50.0%
```

### Count the defect against the commit that caused it

This is the one place the analysis goes wrong quietly. A defect belongs to the arm of the
commit `Fixes:` **points at** — not the arm of the commit that repaired it. They are
routinely different arms, because a fix is usually written later, often on the other side
of the coin flip:

```
a1b2c3d  feat  Arm: baseline    shipped the defect   -> counts against baseline
e4f5a6b  fix   Arm: harness     repaired it          -> counts against nothing
```

Group by the repair instead and the same data reads `harness: 2 defects, baseline: 0` —
the exact inverse of the truth. `scripts/defect-rate.sh` groups by origin, and is verified
against a fixture built so that the wrong grouping produces a visibly different answer.

Two more rules the script already applies, easy to lose if you hand-roll a query:

- **One origin, counted once.** Two repairs of the same commit are one defect, not two.
- **Only commits with a full window of follow-up are eligible.** Recent work has had less
  time to be found broken, so counting all history flatters whatever you shipped last.
  Widening the window raises both arms' rates; it does not favour either.

### Raw queries

Use git's own trailer extraction (`%(trailers:...)`) — one line per commit, immune to
multi-line bodies. Grepping `%b` line-by-line silently misreports.

```bash
# one row per commit: sha, subject, arm, origin
git log --format='%h%x09%s%x09%(trailers:key=Arm,valueonly,separator=%x2C)%x09%(trailers:key=Fixes,valueonly,separator=%x2C)'

# repair commits with no origin — must print nothing
git log --format='%h%x09%s%x09%(trailers:key=Fixes,valueonly)' \
  | awk -F'\t' '$2 ~ /^(fix|hotfix|revert)/ && $3 == ""'

# arm split so far
git log --format='%(trailers:key=Arm,valueonly)' | grep . | sort | uniq -c

# escape hatches — the failure mode to watch
git log --format='%(trailers:key=Fixes,valueonly)' | grep -c '^unknown'
```

Every repair maps to an origin and every commit to an arm, so the induced-defect rate per
arm is a `git log` away with no heuristics in the path.
