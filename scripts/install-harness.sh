#!/usr/bin/env bash
# coding-agent-harness installer.
# Usage: install-harness.sh [--tool cursor|claude|both] [--merge|--override] [--yes] [--target DIR]
set -euo pipefail

TOOL="cursor"; MODE="default"; YES=0; TARGET="$PWD"
MARK_BEGIN='<!-- harness:begin -->'; MARK_END='<!-- harness:end -->'

# Resolve template root: local checkout (script inside repo) or remote fetch.
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" 2>/dev/null && pwd || echo "")"
if [ -n "$SCRIPT_DIR" ] && [ -f "$SCRIPT_DIR/harness-install-files.txt" ]; then
  SRC_ROOT="$(dirname "$SCRIPT_DIR")"
else
  RAW_BASE="${HARNESS_RAW_BASE:-https://raw.githubusercontent.com/guyiluz/coding-agent-harness/master}"
  SRC_ROOT="$(mktemp -d "${TMPDIR:-/tmp}/harness-src.XXXXXX")"
  echo "Fetching manifest from $RAW_BASE ..."
  mkdir -p "$SRC_ROOT/scripts"
  curl -fsSL "$RAW_BASE/scripts/harness-install-files.txt" -o "$SRC_ROOT/scripts/harness-install-files.txt"
  FETCH_REMOTE=1
fi
MANIFEST="$SRC_ROOT/scripts/harness-install-files.txt"

usage() { grep '^# Usage:' "$0" | sed 's/^# //'; }

while [ $# -gt 0 ]; do
  case "$1" in
    --tool) TOOL="${2:?}"; shift 2;;
    --merge) MODE="merge"; shift;;
    --override) MODE="override"; shift;;
    --yes) YES=1; shift;;
    --target) TARGET="${2:?}"; shift 2;;
    -h|--help) usage; exit 0;;
    *) echo "unknown flag: $1" >&2; usage >&2; exit 2;;
  esac
done
case "$TOOL" in cursor|claude|both) ;; *) echo "invalid --tool: $TOOL" >&2; exit 2;; esac
mkdir -p "$TARGET"

# Collect manifest entries for selected sections.
sections="core"; [ "$TOOL" = "cursor" ] && sections="core cursor"
[ "$TOOL" = "claude" ] && sections="core claude"
[ "$TOOL" = "both" ] && sections="core cursor claude"

entries() { # print "SRC|DEST" lines for selected sections
  local cur=""
  while IFS= read -r line; do
    case "$line" in
      \#*|"") continue;;
      \[*\]) cur="${line#[}"; cur="${cur%]}"; continue;;
    esac
    local matched=0
    for s in $sections; do
      if [ "$s" = "$cur" ]; then matched=1; break; fi
    done
    if [ "$matched" = "1" ]; then
      printf '%s\n' "$line" | sed 's/ -> /|/'
    fi
  done < "$MANIFEST"
}

fetch_src() { # ensure SRC exists locally when running remote; echo local path
  local src="$1"
  if [ "${FETCH_REMOTE:-0}" = "1" ] && [ ! -e "$SRC_ROOT/$src" ]; then
    if [[ "$src" == */ ]]; then
      echo "remote install requires a git clone for directory entries" >&2
      echo "run: git clone <repo> && bash coding-agent-harness/scripts/install-harness.sh ..." >&2
      exit 1
    fi
    mkdir -p "$SRC_ROOT/$(dirname "$src")"
    curl -fsSL "$RAW_BASE/$src" -o "$SRC_ROOT/$src"
  fi
  printf '%s' "$SRC_ROOT/$src"
}

# Marker-managed files: append/replace harness block, never clobber user content.
install_marked() { # install_marked <src> <dest>
  local src="$1" dest="$2" block
  block="$(cat "$src")"
  # ensure block is wrapped in markers (source files ship with markers already)
  if ! printf '%s' "$block" | grep -q "$MARK_BEGIN"; then
    block="$MARK_BEGIN
$block
$MARK_END"
  fi
  if [ ! -e "$dest" ]; then
    printf '%s\n' "$block" > "$dest"; echo "installed  ${dest#$TARGET/}"
  elif ! grep -q "$MARK_BEGIN" "$dest"; then
    printf '\n%s\n' "$block" >> "$dest"; echo "appended   ${dest#$TARGET/} (harness block)"
  else
    case "$MODE" in
      merge) echo "skipped    ${dest#$TARGET/} (harness block present)";;
      override|default)
        local blockfile
        blockfile="$(mktemp "${TMPDIR:-/tmp}/harness-block.XXXXXX")"
        printf '%s\n' "$block" > "$blockfile"
        awk -v b="$MARK_BEGIN" -v e="$MARK_END" -v bf="$blockfile" '
          $0==b {inblk=1; while ((getline line < bf) > 0) print line; close(bf); next}
          $0==e {inblk=0; next}
          !inblk {print}
        ' "$dest" > "$dest.tmp" && mv "$dest.tmp" "$dest"
        rm -f "$blockfile"
        echo "updated    ${dest#$TARGET/} (harness block)";;
    esac
  fi
}

copy_one() { # copy_one <abs_src> <dest>
  local src="$1" dest="$2"
  if [ -e "$dest" ]; then
    case "$MODE" in
      merge) echo "skipped    ${dest#$TARGET/}"; return;;
      *) : ;; # default-mode conflicts already aborted; override backed up
    esac
  fi
  mkdir -p "$(dirname "$dest")"
  cp "$src" "$dest"; echo "installed  ${dest#$TARGET/}"
}

copy_entry() { # copy_entry <src_rel> <dest_rel>
  local src_rel="$1" dest_rel="$2" abs_src dest
  abs_src="$(fetch_src "$src_rel")"; dest="$TARGET/$dest_rel"
  case "$dest_rel" in
    AGENTS.md|CLAUDE.md) install_marked "$abs_src" "$dest"; return;;
  esac
  if [[ "$src_rel" == */ ]]; then
    ( cd "$abs_src" && find . -type f ) | sed 's|^\./||' | while IFS= read -r f; do
      copy_one "$abs_src/$f" "$dest$f"
    done
  else
    copy_one "$abs_src" "$dest"
  fi
}

# Remote pre-scan: abort before touching anything if manifest has directory entries.
if [ "${FETCH_REMOTE:-0}" = "1" ]; then
  while IFS='|' read -r src _dest; do
    if [[ "$src" == */ ]]; then
      echo "remote one-liner cannot install directory entries — git clone the repo and run scripts/install-harness.sh from the checkout" >&2
      exit 1
    fi
  done < <(entries)
fi

# Conflict scan (default mode): abort if any destination exists.
if [ "$MODE" = "default" ]; then
  conflicts=""
  while IFS='|' read -r src dest; do
    d="$TARGET/$dest"
    case "$dest" in
      AGENTS.md|CLAUDE.md)
        if [ -e "$d" ] && ! grep -q "$MARK_BEGIN" "$d" 2>/dev/null; then
          conflicts="$conflicts $dest"
        fi
        ;;
      *)
        if [ -e "$d" ]; then
          conflicts="$conflicts $dest"
        fi
        ;;
    esac
  done < <(entries)
  if [ -n "$conflicts" ]; then
    echo "Conflicts in target:$conflicts" >&2
    echo "Use --merge (keep existing, add missing) or --override (backup, replace)." >&2
    exit 1
  fi
fi

# Override: back up conflicting paths first.
if [ "$MODE" = "override" ]; then
  BK="$TARGET/harness-backup-$(date +%Y%m%d%H%M%S)"
  while IFS='|' read -r src dest; do
    d="$TARGET/$dest"
    case "$dest" in AGENTS.md|CLAUDE.md) continue;; esac # marker-managed, not moved
    if [ -e "$d" ]; then
      mkdir -p "$BK/$(dirname "$dest")"; mv "$d" "$BK/$dest"
      echo "backed up  $dest -> ${BK#$TARGET/}/$dest"
    fi
  done < <(entries)
  # AGENTS.md/CLAUDE.md: back up a copy (block gets rewritten in place)
  for f in AGENTS.md CLAUDE.md; do
    if [ -e "$TARGET/$f" ]; then mkdir -p "$BK"; cp "$TARGET/$f" "$BK/$f"; fi
  done
fi

if [ "$YES" -ne 1 ]; then
  echo "Install harness (tool=$TOOL, mode=$MODE) into: $TARGET"
  printf 'Continue? [y/N] '; read -r ans
  case "$ans" in y|Y|yes) ;; *) echo "aborted"; exit 1;; esac
fi

while IFS='|' read -r src dest; do
  copy_entry "$src" "$dest"
done < <(entries)

# Wire the commit-msg hook. Never silently: a hook the user does not know about is
# worse than no hook.
wire_hooks() {
  local hook="$TARGET/.githooks/commit-msg" existing
  [ -f "$hook" ] || return 0
  chmod +x "$hook" "$TARGET/.githooks/arm" 2>/dev/null || true

  if ! git -C "$TARGET" rev-parse --git-dir >/dev/null 2>&1; then
    echo "note: $TARGET is not a git repo — commit-msg hook copied but not wired"
    return 0
  fi

  git -C "$TARGET" config commit.template .gitmessage

  if [ -f "$TARGET/.pre-commit-config.yaml" ]; then
    echo "note: pre-commit detected — core.hooksPath NOT set (the two conflict)."
    echo "      wire the hook through .pre-commit-config.yaml instead:"
    echo "      docs/COMMIT_CONVENTION.md § Enforcement"
    return 0
  fi

  existing="$(git -C "$TARGET" config --local --get core.hooksPath 2>/dev/null || true)"
  if [ -n "$existing" ] && [ "$existing" != ".githooks" ]; then
    echo "note: core.hooksPath already set to '$existing' — left alone."
    echo "      chain or move .githooks/commit-msg yourself; see docs/COMMIT_CONVENTION.md"
    return 0
  fi

  git -C "$TARGET" config core.hooksPath .githooks
  echo "configured core.hooksPath=.githooks (fix-attribution enforced)"
  echo "reminder: assign each story branch an arm before its first commit:"
  echo "          .githooks/arm flip"
}
wire_hooks

echo "Done. Next: fill docs/TOOL_REGISTRY.md and docs/ARCHITECTURE.md marked sections."
