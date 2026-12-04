#!/usr/bin/env bash
# Install a kit into a project (default) or at user level.
#
# install.sh --kit <kit> --tool <claude-code|codex|gemini|copy>
#            [--target project|user] [--project <dir>] [--dry-run] [--yes] [--update]
#
# It always prints its plan first. It writes only with --yes, and never with
# --dry-run. Before writing it copies every file it will change into a backup
# folder. In the instructions file (CLAUDE.md, AGENTS.md, GEMINI.md) it owns
# only the lines between the ai-workflow markers; everything else stays byte
# for byte. If a file it installed earlier was edited since, it stops, shows
# the edit, and changes nothing: move the edit into a *.local.md add-on.
# --update takes the kit, tool and target from the last install's lock.
# Exit: 0 done or planned, 1 stopped (local edits, broken file), 2 bad usage.
set -u

CLONE="$(cd "$(dirname "$0")/.." && pwd)"
# shellcheck source=scripts/kit-lib.sh
. "$CLONE/scripts/kit-lib.sh"

usage() { sed -n '4,5p' "$0" | sed 's/^# *//' >&2; exit 2; }

KIT="" TOOL="" TARGET="" PROJECT="$PWD" DRY=0 YES=0 UPDATE=0
while [ $# -gt 0 ]; do
  case "$1" in
    --kit) [ $# -ge 2 ] || usage; KIT="$2"; shift 2 ;;
    --tool) [ $# -ge 2 ] || usage; TOOL="$2"; shift 2 ;;
    --target) [ $# -ge 2 ] || usage; TARGET="$2"; shift 2 ;;
    --project) [ $# -ge 2 ] || usage; PROJECT="$2"; shift 2 ;;
    --dry-run) DRY=1; shift ;;
    --yes) YES=1; shift ;;
    --update) UPDATE=1; shift ;;
    *) usage ;;
  esac
done
PROJECT="$(cd "$PROJECT" 2>/dev/null && pwd)" || { echo "no such project folder" >&2; exit 2; }

# Where the lock lives decides where an earlier install is found.
project_lock="$PROJECT/.ai-workflow/installed.lock"
user_lock="$(user_config_dir)/installed.lock"
if [ "$UPDATE" -eq 1 ]; then
  if [ "$TARGET" = "user" ] || { [ -z "$TARGET" ] && [ ! -f "$project_lock" ] && [ -f "$user_lock" ]; }; then
    prev="$user_lock"; else prev="$project_lock"; fi
  [ -f "$prev" ] || { echo "nothing to update: no $prev" >&2; exit 2; }
  [ -n "$KIT" ] || KIT="$(lock_value "$prev" kit)"
  [ -n "$TOOL" ] || TOOL="$(lock_value "$prev" tool)"
  [ -n "$TARGET" ] || TARGET="$(lock_value "$prev" target)"
fi
[ -n "$TARGET" ] || TARGET=project

KITFILE="$CLONE/kits/$KIT.md"
[ -n "$KIT" ] && [ -f "$KITFILE" ] || { echo "unknown kit '$KIT' (see kits/)" >&2; exit 2; }
case "$TOOL" in claude-code|codex|gemini|copy) ;; *) echo "unknown tool '$TOOL'" >&2; exit 2 ;; esac
case "$TARGET" in project|user) ;; *) echo "unknown target '$TARGET'" >&2; exit 2 ;; esac
[ "$TARGET:$TOOL" != "user:copy" ] || { echo "copy mode installs into a project only" >&2; exit 2; }
case "$TARGET:$TOOL:$CLONE" in
  user:claude-code:*" "*|user:gemini:*" "*)
    echo "the clone path '$CLONE' contains a space, which an @-import can't load; clone the repo to a path without spaces (for example ~/.ai-workflow)" >&2
    exit 2 ;;
esac

STAMP="$(date -u +%Y%m%dT%H%M%SZ)"
if [ "$TARGET" = project ]; then
  BASE="$PROJECT" ROOTREF=".ai-workflow" ADDON=".ai-workflow.local"
  LOCK="$project_lock" BACKUP="$PROJECT/.ai-workflow-backup/$STAMP" CLAUDE_DIR="$PROJECT/.claude"
  if [ "$TOOL" = copy ]; then MODE=copy; else MODE=vendored; fi
else
  BASE="" ROOTREF="$CLONE" ADDON="$(user_config_dir)/local"
  LOCK="$user_lock" BACKUP="$(user_config_dir)/backup/$STAMP" CLAUDE_DIR="$HOME/.claude" MODE=reference
fi
INSTR="$(instructions_file "$TOOL" "$TARGET" "$PROJECT")"

rel() { if [ -n "$BASE" ]; then printf '%s\n' "${1#"$BASE"/}"; else printf '%s\n' "$1"; fi; }

STAGE="$(mktemp -d "${TMPDIR:-/tmp}/aiwf-install.XXXXXX")"
trap 'rm -rf "$STAGE"' EXIT
MANIFEST="$STAGE/manifest"; : > "$MANIFEST"
n=0
stage() { # stage <staged file> <destination>: record one file to write
  printf '%s\t%s\n' "$1" "$2" >> "$MANIFEST"
}
next_slot() { n=$((n + 1)); SLOT="$STAGE/f$n"; } # sets SLOT; no subshell, so n persists

replace_literal() { # replace_literal <from> <to> < in > out, no regex, no escapes
  FROM="$1" TO="$2" awk '{ s = $0; out = ""
    while ((i = index(s, ENVIRON["FROM"])) > 0) { out = out substr(s, 1, i - 1) ENVIRON["TO"]; s = substr(s, i + length(ENVIRON["FROM"])) }
    print out s }'
}
fill() { replace_literal '<root>' "$ROOTREF" | replace_literal '<addon-dir>' "$ADDON"; }

CORE="$(fm_list "$KITFILE" core)"
PROCS="$(fm_list "$KITFILE" procedures)"

# 1. Vendored copies of the kit (project target only).
VENDORED="kits/$KIT.md
$CORE"
for p in $PROCS; do VENDORED="$VENDORED
core/procedures/$p.md"; done
if [ "$TARGET" = project ]; then
  while IFS= read -r f; do
    [ -n "$f" ] || continue
    [ -f "$CLONE/$f" ] || { echo "kit lists a missing file: $f" >&2; exit 1; }
    next_slot; s="$SLOT"; cp "$CLONE/$f" "$s"; stage "$s" "$PROJECT/.ai-workflow/$f"
  done <<< "$VENDORED"
fi

# 2. Claude Code wrappers.
if [ "$TOOL" = claude-code ]; then
  for p in $PROCS; do
    for w in "skills/$p/SKILL.md" "commands/$p.md" "agents/$p.md"; do
      [ -f "$CLONE/adapters/claude-code/$w" ] || continue
      next_slot; s="$SLOT"; fill < "$CLONE/adapters/claude-code/$w" > "$s"; stage "$s" "$CLAUDE_DIR/$w"
    done
  done
fi

# 3. The marked block for the instructions file.
case "$TOOL" in
  claude-code) TMPL="$CLONE/adapters/claude-code/CLAUDE.md.tmpl" ;;
  gemini) TMPL="$CLONE/adapters/gemini/GEMINI.md.tmpl" ;;
  *) TMPL="$CLONE/adapters/codex/AGENTS.md.tmpl" ;;
esac
FILES="$STAGE/files"; : > "$FILES"
case "$TOOL" in
  claude-code|gemini)
    while IFS= read -r f; do [ -n "$f" ] && printf '@%s/%s\n' "$ROOTREF" "$f"; done <<< "$CORE" >> "$FILES" ;;
  codex)
    # shellcheck disable=SC2016 # literal backticks for Markdown
    while IFS= read -r f; do [ -n "$f" ] && printf -- '- `%s/%s`\n' "$ROOTREF" "$f"; done <<< "$CORE" >> "$FILES" ;;
  copy)
    while IFS= read -r f; do
      [ -n "$f" ] || continue
      printf '\n<!-- %s -->\n\n' "$f"; fill < "$CLONE/$f"
    done <<< "$VENDORED" | sed -n '/./,$p' >> "$FILES" ;;
esac
if [ "$TOOL" = gemini ] || [ "$TOOL" = codex ]; then
  # shellcheck disable=SC2016 # literal backticks for Markdown
  { printf '\nProcedures (follow the one that matches the task):\n\n'
    for p in $PROCS; do printf -- '- %s: `%s/core/procedures/%s.md`\n' "$p" "$ROOTREF" "$p"; done; } >> "$FILES"
fi
BLOCK="$STAGE/block"
sed -n '/^<!-- ai-workflow:begin -->$/,/^<!-- ai-workflow:end -->$/p' "$TMPL" |
  awk -v f="$FILES" '$0 == "{{FILES}}" { while ((getline l < f) > 0) print l; next } { print }' | fill > "$BLOCK"

next_slot; s="$SLOT"
if [ -f "$INSTR" ]; then
  b="$(grep -nE "$BEGIN_RE" "$INSTR" | cut -d: -f1)"
  e="$(grep -nE "$END_RE" "$INSTR" | cut -d: -f1)"
  if [ -z "$b" ] && [ -z "$e" ]; then
    cat "$INSTR" > "$s"
    [ ! -s "$INSTR" ] || [ "$(tail -c 1 "$INSTR" | od -An -c | tr -d ' ')" = '\n' ] || printf '\n' >> "$s"
    [ ! -s "$INSTR" ] || printf '\n' >> "$s"
    cat "$BLOCK" >> "$s"
  elif [ "$(printf '%s\n' "$b" | wc -l)" -eq 1 ] && [ "$(printf '%s\n' "$e" | wc -l)" -eq 1 ] && [ -n "$e" ] && [ "$b" -lt "$e" ]; then
    { [ "$b" -eq 1 ] || head -n $((b - 1)) "$INSTR"; cat "$BLOCK"; tail -n +$((e + 1)) "$INSTR"; } > "$s"  # BSD head rejects -n 0
  else
    echo "$(rel "$INSTR") has a broken or repeated ai-workflow block; fix it by hand, then run this again" >&2
    exit 1
  fi
else
  cp "$BLOCK" "$s"
fi
stage "$s" "$INSTR"

# 4. The lock, hashing every file the installer owns (not the instructions file).
next_slot; LOCKSTAGE="$SLOT"
{
  printf 'repo=%s\n' "$(safe_repo_url "$CLONE")"
  printf 'commit=%s\n' "$(git -C "$CLONE" rev-parse HEAD 2>/dev/null || echo unknown)"
  printf 'kit=%s\ntool=%s\ntarget=%s\nmode=%s\nroot=%s\n' "$KIT" "$TOOL" "$TARGET" "$MODE" "$ROOTREF"
  printf 'installed_at=%s\n' "$(date -u +%Y-%m-%dT%H:%M:%SZ)"
  printf 'block sha256=%s\n' "$(sha256 "$BLOCK")"
  while IFS="$(printf '\t')" read -r src dest; do
    [ "$dest" = "$INSTR" ] && continue
    printf 'file=%s sha256=%s\n' "$(rel "$dest")" "$(sha256 "$src")"
  done < "$MANIFEST"
} > "$LOCKSTAGE"
stage "$LOCKSTAGE" "$LOCK"

# 5. Stop if a file from the last install was edited since.
if [ -f "$LOCK" ]; then
  edited=0
  while IFS="$(printf '\t')" read -r path hash; do
    if [ -n "$BASE" ]; then abs="$BASE/$path"; else abs="$path"; fi
    [ -f "$abs" ] || continue
    [ "$(sha256 "$abs")" = "$hash" ] && continue
    edited=1
    echo "edited since the last install: $path"
    # Diff against the version that was installed when the clone still has it,
    # so only the user's own change shows; else against the new version.
    was="$STAGE/was"; prev_commit="$(lock_value "$LOCK" commit)"
    case "$path" in
      .ai-workflow/*) git -C "$CLONE" show "$prev_commit:${path#.ai-workflow/}" > "$was" 2>/dev/null || : > "$was" ;;
      *) : > "$was" ;;
    esac
    if [ ! -s "$was" ]; then awk -F '\t' -v d="$abs" '$2 == d {print $1; exit}' "$MANIFEST" | xargs -I{} cp {} "$was" 2>/dev/null; fi
    if [ -s "$was" ]; then diff -u "$was" "$abs" | sed '1,2d'; else sed 's/^/  /' "$abs"; fi
  done < <(lock_files "$LOCK")
  old_block="$(awk 'index($0, "block sha256=") == 1 {print substr($0, 14); exit}' "$LOCK")"
  if [ -n "$old_block" ] && [ -f "$INSTR" ] && grep -qE "$BEGIN_RE" "$INSTR"; then
    block_of "$INSTR" > "$STAGE/cur-block"
    if [ "$(sha256 "$STAGE/cur-block")" != "$old_block" ]; then
      edited=1
      echo "edited since the last install: the ai-workflow block in $(rel "$INSTR")"
      diff -u "$BLOCK" "$STAGE/cur-block" | sed '1,2d'
    fi
  fi
  if [ "$edited" -eq 1 ]; then
    echo "Stopped: nothing was changed. Move your edits into a *.local.md add-on in $ADDON, or restore the files, then run this again." >&2
    exit 1
  fi
fi

# 6. The plan.
echo "Install plan: kit $KIT, tool $TOOL, target $TARGET ($MODE)"
[ "$(fm_value "$KITFILE" status)" != "outline" ] || echo "Note: the $KIT kit is an outline and still in progress."
changes=0
while IFS="$(printf '\t')" read -r src dest; do
  if [ ! -f "$dest" ]; then echo "  create   $(rel "$dest")"; changes=1
  elif [ "$dest" = "$LOCK" ]; then echo "  replace  $(rel "$dest")"
  elif ! cmp -s "$src" "$dest"; then
    echo "  replace  $(rel "$dest")"; changes=1
    diff -u "$dest" "$src" | sed -e '1,2d' -e 's/^/      /'
  else echo "  same     $(rel "$dest")"; fi
done < "$MANIFEST"
if [ -f "$LOCK" ]; then
  while IFS="$(printf '\t')" read -r path _; do
    if [ -n "$BASE" ]; then abs="$BASE/$path"; else abs="$path"; fi
    awk -F '\t' -v d="$abs" '$2 == d {found=1} END {exit !found}' "$MANIFEST" ||
      echo "  left     $path (no longer in the kit; delete it if you don't use it)"
  done < <(lock_files "$LOCK")
fi
tp="$(third_party "$KITFILE")"
if [ -n "$tp" ]; then
  echo "Third-party skills this kit uses (not installed by this script):"
  printf '%s\n' "$tp" | awk -F '\t' '{printf "  %s %s (used by: %s)\n", $1, $2, $3}'
fi
echo "Files that change are backed up to $(rel "$BACKUP")/ first."

if [ "$DRY" -eq 1 ] || [ "$YES" -eq 0 ]; then
  echo "Nothing written. Run again with --yes to apply this plan."
  exit 0
fi
[ "$changes" -eq 1 ] || { echo "Already up to date."; exit 0; }

# 7. Back up, then write.
while IFS="$(printf '\t')" read -r src dest; do
  [ -f "$dest" ] || continue
  cmp -s "$src" "$dest" && continue
  if [ -n "$BASE" ]; then b="$BACKUP/$(rel "$dest")"; else b="$BACKUP$dest"; fi
  mkdir -p "$(dirname "$b")" && cp -p "$dest" "$b"
done < "$MANIFEST"
while IFS="$(printf '\t')" read -r src dest; do
  [ -f "$dest" ] && cmp -s "$src" "$dest" && continue
  mkdir -p "$(dirname "$dest")" && cp "$src" "$dest"
done < "$MANIFEST"
if [ "$TARGET" = user ]; then echo "Installed. Check it with: scripts/doctor.sh --user"
else echo "Installed. Check it with: scripts/doctor.sh --project '$PROJECT'"; fi
