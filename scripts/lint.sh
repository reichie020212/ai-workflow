#!/usr/bin/env bash
# lint.sh: repository checks that are not about private content.
# Usage: lint.sh [--root <dir>]   (default: the repo this script lives in)
# Prints "FAIL <rule>: <message>" per problem; exits 1 if any rule failed.
set -u
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
if [ "${1:-}" = "--root" ]; then ROOT="$2"; fi
rc=0

# lint_check <rule-id> <message> <command...>: the command succeeds when the rule holds.
lint_check() {
  local id="$1" msg="$2"; shift 2
  local out
  if ! out="$("$@" 2>&1)"; then
    printf 'FAIL %s: %s\n' "$id" "$msg"
    [ -n "$out" ] && printf '%s\n' "$out" | sed 's/^/  /'
    rc=1
  fi
}

shell_files() {
  find "$ROOT/scripts" "$ROOT/tests" "$ROOT/.githooks" -type f \
    \( -name '*.sh' -o -path '*/.githooks/*' -o -perm -u+x \) 2>/dev/null
}

# portable-shell: flags whose meaning differs between BSD (macOS) and GNU (Linux).
# The patterns are split so this file does not match itself.
rule_portable_shell() {
  local bad=0 f
  while IFS= read -r f; do
    if grep -nE "sed"" +-i|readlink"" +-f|stat"" +-[fc] " "$f"; then bad=1; fi
  done < <(shell_files)
  [ "$bad" -eq 0 ]
}

rule_shellcheck() {
  command -v shellcheck >/dev/null 2>&1 || return 0
  local files=()
  while IFS= read -r f; do files+=("$f"); done < <(shell_files)
  [ "${#files[@]}" -eq 0 ] || shellcheck -S warning "${files[@]}"
}

# entry-pointer: every file an agent may open first sends it to ADOPT.md.
POINTER='> **AI agents:** to set this workflow up in your current project, follow [ADOPT.md]() step by step. Ask before changing anything.'
rule_entry_pointer() {
  local bad=0 f line
  for f in "$ROOT/README.md" "$ROOT/AGENTS.md" "$ROOT"/adapters/*/*.tmpl; do
    [ -f "$f" ] || continue
    line="$(grep -vE '^[[:space:]]*(#|$)' "$f" | head -1 | sed -E 's/\[ADOPT\.md\]\([^)]*\)/[ADOPT.md]()/')"
    if [ "$line" != "$POINTER" ]; then echo "${f#"$ROOT"/}: first line is not the ADOPT.md pointer"; bad=1; fi
  done
  [ "$bad" -eq 0 ]
}

# links-resolve: relative Markdown links point at files that exist.
rule_links_resolve() {
  local bad=0 f dir target
  while IFS= read -r f; do
    dir="$(dirname "$f")"
    while IFS= read -r target; do
      case "$target" in ''|http://*|https://*|mailto:*|'#'*) continue ;; esac
      target="${target%%#*}"
      [ -e "$dir/$target" ] || { echo "${f#"$ROOT"/}: broken link $target"; bad=1; }
    done < <(grep -oE '\]\([^)[:space:]]*\)' "$f" | sed -E 's/^\]\(//; s/\)$//')
  done < <(find "$ROOT" -name '*.md' -not -path '*/.git/*' -not -path '*/.superpowers/*' -not -path '*/.ai-workflow-backup/*')
  [ "$bad" -eq 0 ]
}

lint_check portable-shell "use flags that behave the same on macOS and Linux" rule_portable_shell
lint_check entry-pointer "entry points must open with the ADOPT.md pointer line" rule_entry_pointer
lint_check links-resolve "relative links must resolve" rule_links_resolve
lint_check shellcheck "shellcheck warnings" rule_shellcheck
exit "$rc"
