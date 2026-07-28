#!/usr/bin/env sh
# defect-rate.sh [window_days]      default: 30
#
# Induced-defect rate per measurement arm, from the `Fixes:` and `Arm:` trailers.
#
#   arm        commits   induced   rate
#   harness         62         7   11.3%
#   baseline        58        14   24.1%
#
# THE GROUPING THAT MATTERS
# -------------------------
# A commit is counted against the arm of the commit that *introduced* the defect —
# the one `Fixes:` points at — never the arm of the commit that repaired it. Those
# are routinely different arms, and grouping by the repair inverts the result:
#
#   a1b2c3d  feat  Arm: baseline    <- shipped the defect   ... counts against baseline
#   e4f5a6b  fix   Arm: harness     <- repaired it          ... counts against nothing
#
# THE WINDOW
# ----------
# Recent commits have had less time to be found buggy, so counting all history
# flatters whatever you did most recently. Only commits with at least `window_days`
# of follow-up are eligible, and only repairs landing within that window count.
# Widening the window raises both rates; it does not favour either arm.

set -eu

W_DAYS=${1:-30}
W_SECS=$((W_DAYS * 86400))

git rev-parse --git-dir >/dev/null 2>&1 || { echo "not a git repo" >&2; exit 1; }

TMP=$(mktemp -d "${TMPDIR:-/tmp}/defect-rate.XXXXXX")
trap 'rm -rf "$TMP"' EXIT INT TERM

TAB=$(printf '\t')
HEAD_TIME=$(git log -1 --format=%ct)

# Every commit carrying an arm: sha, commit time, arm.
git log --format="%H${TAB}%ct${TAB}%(trailers:key=Arm,valueonly,separator=%x2C)" \
  | awk -F"$TAB" '$3 != "" && $3 != "unassigned"' > "$TMP/arms"

# Every repair: the origin it names (resolved to a full sha) and when the repair landed.
git log --format="%H${TAB}%ct${TAB}%(trailers:key=Fixes,valueonly,separator=%x2C)" \
  | awk -F"$TAB" '$3 != ""' \
  | while IFS="$TAB" read -r _sha ct refs; do
      printf '%s\n' "$refs" | tr ',' '\n' | while read -r ref; do
        ref=$(printf '%s' "$ref" | tr -d ' ')
        [ -n "$ref" ] || continue
        case "$ref" in unknown|Unknown|UNKNOWN) continue ;; esac
        full=$(git rev-parse --verify --quiet "$ref^{commit}") || continue
        printf '%s%s%s\n' "$full" "$TAB" "$ct"
      done
    done > "$TMP/repairs"

awk -F"$TAB" -v head="$HEAD_TIME" -v w="$W_SECS" -v wd="$W_DAYS" '
  FNR == NR { arm[$1] = $3; ctime[$1] = $2; next }
  # a repair counts only if it landed within the window after its origin
  ($1 in arm) && ($2 - ctime[$1]) <= w { induced[$1] = 1 }
  END {
    seen = 0
    for (sha in arm) seen++
    if (seen == 0) {
      print "(no commits carry an Arm: trailer yet — nothing to compare)"
      exit
    }
    for (sha in arm) {
      if (head - ctime[sha] < w) { censored[arm[sha]]++; continue }  # not enough follow-up yet
      total[arm[sha]]++
      if (sha in induced) bad[arm[sha]]++
    }
    printf "%-10s %8s %9s %8s\n", "arm", "commits", "induced", "rate"
    n = 0
    for (a in total) {
      n++
      printf "%-10s %8d %9d %7.1f%%\n", a, total[a], bad[a] + 0, 100 * (bad[a] + 0) / total[a]
    }
    if (n == 0) print "(no commits yet have " wd " days of follow-up)"
    for (a in censored)
      printf "  %s: %d commit(s) too recent to judge (< %d days)\n", a, censored[a], wd
  }
' "$TMP/arms" "$TMP/repairs"
