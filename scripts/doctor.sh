#!/usr/bin/env bash
# Check an install: doctor.sh [--project <dir> | --user]
# One line per check, "ok", "WARN" or "FAIL"; exit 1 if anything failed.
set -u

CLONE="$(cd "$(dirname "$0")/.." && pwd)"
# shellcheck source=scripts/kit-lib.sh
. "$CLONE/scripts/kit-lib.sh"

PROJECT="$PWD" TARGET=project
while [ $# -gt 0 ]; do
  case "$1" in
    --project) [ $# -ge 2 ] || { echo "usage: doctor.sh [--project <dir> | --user]" >&2; exit 2; }; PROJECT="$2"; shift 2 ;;
    --user) TARGET=user; shift ;;
    *) echo "usage: doctor.sh [--project <dir> | --user]" >&2; exit 2 ;;
  esac
done

fails=0
say() { printf '%-4s %s\n' "$1" "$2"; [ "$1" != FAIL ] || fails=1; }

if [ "$TARGET" = user ]; then
  BASE="" LOCK="$(user_config_dir)/installed.lock" ADDON="$(user_config_dir)/local" CLAUDE_DIR="$HOME/.claude"
else
  PROJECT="$(cd "$PROJECT" 2>/dev/null && pwd)" || { echo "no such project folder" >&2; exit 2; }
  BASE="$PROJECT" LOCK="$PROJECT/.ai-workflow/installed.lock" ADDON="$PROJECT/.ai-workflow.local" CLAUDE_DIR="$PROJECT/.claude"
fi
resolve() { case "$1" in /*) printf '%s\n' "$1" ;; *) printf '%s/%s\n' "$BASE" "$1" ;; esac; }

if [ ! -f "$LOCK" ]; then
  say FAIL "installed.lock not found at $LOCK: nothing is installed here"
  exit 1
fi
KIT="$(lock_value "$LOCK" kit)" TOOL="$(lock_value "$LOCK" tool)" ROOTREF="$(lock_value "$LOCK" root)"
say ok "installed.lock: kit $KIT, tool $TOOL, $(lock_value "$LOCK" mode), commit $(lock_value "$LOCK" commit | cut -c1-7)"

# Every file the installer wrote is there and unchanged.
total=0 bad=0
while IFS="$(printf '\t')" read -r path hash; do
  total=$((total + 1)); abs="$(resolve "$path")"
  if [ ! -f "$abs" ]; then say FAIL "missing: $path"; bad=1
  elif [ "$(sha256 "$abs")" != "$hash" ]; then say FAIL "changed since install: $path (move edits into a *.local.md add-on)"; bad=1; fi
done < <(lock_files "$LOCK")
[ "$bad" -eq 1 ] || say ok "$total installed files present and unchanged"

# Every wrapper points at a procedure that exists.
if [ "$TOOL" = claude-code ]; then
  wbad=0 wtotal=0
  for w in "$CLAUDE_DIR"/skills/*/SKILL.md "$CLAUDE_DIR"/commands/*.md "$CLAUDE_DIR"/agents/*.md; do
    [ -f "$w" ] || continue
    target="$(sed -n -E 's#^Follow (.*/core/procedures/[A-Za-z0-9_-]+\.md) exactly\..*#\1#p' "$w" | head -1)"
    [ -n "$target" ] || continue
    wtotal=$((wtotal + 1))
    [ -f "$(resolve "$target")" ] || { say FAIL "wrapper $w points at a missing $target"; wbad=1; }
  done
  [ "$wbad" -eq 1 ] || say ok "$wtotal wrappers resolve"
fi

# The marked block is there exactly once.
INSTR="$(instructions_file "$TOOL" "$TARGET" "$BASE")"
if [ ! -f "$INSTR" ]; then
  say FAIL "marked block: $INSTR is missing"
else
  nb="$(grep -cE "$BEGIN_RE" "$INSTR")" ne="$(grep -cE "$END_RE" "$INSTR")"
  if [ "$nb" = 1 ] && [ "$ne" = 1 ]; then say ok "marked block present once in $(basename "$INSTR")"
  else say FAIL "marked block found $nb begin and $ne end markers in $INSTR; expected one of each"; fi
  # Every file the block loads or names exists: an @-import that dangles fails silently.
  ibad=0 itotal=0
  while IFS= read -r ref; do
    [ -n "$ref" ] || continue
    itotal=$((itotal + 1))
    [ -f "$(resolve "$ref")" ] || { say FAIL "the block points at a missing $ref"; ibad=1; }
  done < <(block_of "$INSTR" | sed -n -E -e 's/^@(.+)$/\1/p' -e 's/^- (.*: )?`([^`]+\/core\/[^`]+)`$/\2/p')
  [ "$ibad" -eq 1 ] || say ok "$itotal files the block loads or names exist"
fi

# Third-party skills at their pinned versions (Claude Code only).
KITFILE="$(resolve "$ROOTREF")/kits/$KIT.md"
if [ "$TOOL" = claude-code ] && [ -f "$KITFILE" ]; then
  while IFS="$(printf '\t')" read -r name version used; do
    [ -n "$name" ] || continue
    found="$(find "$HOME/.claude/plugins" -type d -path "*/$name/$version" 2>/dev/null | head -1)"
    if [ -n "$found" ] || [ -d "$HOME/.claude/skills/$name" ]; then say ok "third-party $name $version"
    else say WARN "third-party $name $version not found; these lose a step: $used"; fi
  done < <(third_party "$KITFILE")
fi

# Local add-ons in effect.
addons="$(find "$ADDON" -maxdepth 1 -name '*.local.md' 2>/dev/null | sort)"
if [ -n "$addons" ]; then
  printf '%s\n' "$addons" | while IFS= read -r a; do say ok "add-on $(basename "$a")"; done
else say ok "add-ons: none in $ADDON"; fi

exit "$fails"
