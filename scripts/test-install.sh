#!/usr/bin/env bash
# Installer scenario tests. Run from template repo root: bash scripts/test-install.sh
set -u
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
INSTALLER="$ROOT/scripts/install-harness.sh"
PASS=0; FAIL=0
t() { # t <name> <expected_exit> <cmd...>
  local name="$1" want="$2"; shift 2
  "$@" >/dev/null 2>&1; local got=$?
  if [ "$got" -eq "$want" ]; then PASS=$((PASS+1)); echo "ok   $name"
  else FAIL=$((FAIL+1)); echo "FAIL $name (exit $got, want $want)"; fi
}
tmp() { mktemp -d "${TMPDIR:-/tmp}/harness-test.XXXXXX"; }

# 1. clean install, default tool=cursor
D=$(tmp)
t "clean install exits 0" 0 bash "$INSTALLER" --yes --target "$D"
[ -f "$D/AGENTS.md" ] && [ -d "$D/docs/templates" ] && [ -f "$D/.cursor/rules/harness.mdc" ] \
  && [ -f "$D/.cursorignore" ] && [ ! -e "$D/CLAUDE.md" ] && [ ! -d "$D/docs/superpowers" ] \
  && { PASS=$((PASS+1)); echo "ok   clean install layout"; } \
  || { FAIL=$((FAIL+1)); echo "FAIL clean install layout"; }

# 2. conflict aborts by default
D=$(tmp); echo "mine" > "$D/AGENTS.md"
t "conflict aborts" 1 bash "$INSTALLER" --yes --target "$D"
grep -q '^mine$' "$D/AGENTS.md" && ! grep -q 'harness:begin' "$D/AGENTS.md" \
  && { PASS=$((PASS+1)); echo "ok   conflict leaves file untouched"; } \
  || { FAIL=$((FAIL+1)); echo "FAIL conflict leaves file untouched"; }

# 3. merge appends harness block to existing AGENTS.md, skips existing files
D=$(tmp); echo "mine" > "$D/AGENTS.md"; mkdir -p "$D/docs"; echo "custom" > "$D/docs/GLOSSARY.md"
t "merge exits 0" 0 bash "$INSTALLER" --yes --merge --target "$D"
head -1 "$D/AGENTS.md" | grep -q '^mine$' && grep -q 'harness:begin' "$D/AGENTS.md" \
  && grep -q '^custom$' "$D/docs/GLOSSARY.md" && [ -f "$D/docs/HARNESS.md" ] \
  && { PASS=$((PASS+1)); echo "ok   merge preserves + appends"; } \
  || { FAIL=$((FAIL+1)); echo "FAIL merge preserves + appends"; }

# 4. merge is idempotent (second run adds nothing)
before=$(cat "$D/AGENTS.md")
t "merge rerun exits 0" 0 bash "$INSTALLER" --yes --merge --target "$D"
[ "$before" = "$(cat "$D/AGENTS.md")" ] \
  && { PASS=$((PASS+1)); echo "ok   merge idempotent"; } \
  || { FAIL=$((FAIL+1)); echo "FAIL merge idempotent"; }

# 5. override backs up and installs fresh
D=$(tmp); echo "mine" > "$D/AGENTS.md"
t "override exits 0" 0 bash "$INSTALLER" --yes --override --target "$D"
ls -d "$D"/harness-backup-* >/dev/null 2>&1 && grep -q 'harness:begin' "$D/AGENTS.md" \
  && grep -q '^mine$' "$D"/harness-backup-*/AGENTS.md \
  && { PASS=$((PASS+1)); echo "ok   override backs up"; } \
  || { FAIL=$((FAIL+1)); echo "FAIL override backs up"; }

# 6. --tool claude installs claude adapter, no cursor files
D=$(tmp)
t "claude install exits 0" 0 bash "$INSTALLER" --yes --tool claude --target "$D"
[ -f "$D/CLAUDE.md" ] && [ -d "$D/.claude/agents" ] && [ ! -d "$D/.cursor" ] \
  && { PASS=$((PASS+1)); echo "ok   claude layout"; } \
  || { FAIL=$((FAIL+1)); echo "FAIL claude layout"; }

# 7. --tool claude with existing CLAUDE.md merges via marker block
D=$(tmp); echo "my rules" > "$D/CLAUDE.md"
t "claude merge exits 0" 0 bash "$INSTALLER" --yes --tool claude --merge --target "$D"
head -1 "$D/CLAUDE.md" | grep -q '^my rules$' && grep -q 'harness:begin' "$D/CLAUDE.md" \
  && { PASS=$((PASS+1)); echo "ok   CLAUDE.md marker append"; } \
  || { FAIL=$((FAIL+1)); echo "FAIL CLAUDE.md marker append"; }

# 8. --tool both installs both adapters
D=$(tmp)
t "both exits 0" 0 bash "$INSTALLER" --yes --tool both --target "$D"
[ -d "$D/.cursor" ] && [ -f "$D/CLAUDE.md" ] && [ -d "$D/.claude" ] \
  && { PASS=$((PASS+1)); echo "ok   both layout"; } \
  || { FAIL=$((FAIL+1)); echo "FAIL both layout"; }

# 9. bad tool flag rejected
D=$(tmp)
t "bad --tool rejected" 2 bash "$INSTALLER" --yes --tool vim --target "$D"

# 10. marker-block rewrite: override actually rewrites harness block content, preserves surrounding user content
D=$(tmp)
t "marker rewrite clean install exits 0" 0 bash "$INSTALLER" --yes --target "$D"
# Corrupt a line INSIDE the harness block (use a string that is known to exist in AGENTS.md source)
sed -i '' 's/intake-planner/CORRUPTED/' "$D/AGENTS.md"
grep -q 'CORRUPTED' "$D/AGENTS.md" \
  && { PASS=$((PASS+1)); echo "ok   corruption seeded"; } \
  || { FAIL=$((FAIL+1)); echo "FAIL corruption seeded (sed did not match)"; }
# Append a user line AFTER the end marker (outside harness block)
printf '\nmy-custom-line\n' >> "$D/AGENTS.md"
# Re-run with --override; install_marked should rewrite the harness block, preserve user content
t "marker rewrite override exits 0" 0 bash "$INSTALLER" --yes --override --target "$D"
# Assert corrupted line is restored (original text present)
grep -q 'intake-planner' "$D/AGENTS.md" \
  && { PASS=$((PASS+1)); echo "ok   marker rewrite restores original content"; } \
  || { FAIL=$((FAIL+1)); echo "FAIL marker rewrite restores original content (intake-planner missing)"; }
# Assert CORRUPTED string is gone
! grep -q 'CORRUPTED' "$D/AGENTS.md" \
  && { PASS=$((PASS+1)); echo "ok   marker rewrite removes corrupted line"; } \
  || { FAIL=$((FAIL+1)); echo "FAIL marker rewrite leaves CORRUPTED in file"; }
# Assert user content outside markers is preserved
grep -q '^my-custom-line$' "$D/AGENTS.md" \
  && { PASS=$((PASS+1)); echo "ok   marker rewrite preserves user content outside block"; } \
  || { FAIL=$((FAIL+1)); echo "FAIL marker rewrite preserves user content outside block"; }
# Assert markers appear exactly once each
[ "$(grep -c 'harness:begin' "$D/AGENTS.md")" -eq 1 ] \
  && { PASS=$((PASS+1)); echo "ok   marker rewrite: begin marker appears exactly once"; } \
  || { FAIL=$((FAIL+1)); echo "FAIL marker rewrite: begin marker count != 1"; }
[ "$(grep -c 'harness:end' "$D/AGENTS.md")" -eq 1 ] \
  && { PASS=$((PASS+1)); echo "ok   marker rewrite: end marker appears exactly once"; } \
  || { FAIL=$((FAIL+1)); echo "FAIL marker rewrite: end marker count != 1"; }

echo "----"; echo "pass=$PASS fail=$FAIL"
[ "$FAIL" -eq 0 ]
