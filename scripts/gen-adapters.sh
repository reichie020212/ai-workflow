#!/usr/bin/env bash
# Generate the Claude Code wrappers (skills, commands, agents) from the
# procedures' front matter. Usage: gen-adapters.sh [--check] [--root <dir>]
#   --root   the folder holding core/ (default: this repository)
#   --check  write nothing; exit 1 if a committed wrapper differs from what
#            would be generated, or is missing, or no longer has a procedure
# The wrappers keep the literal placeholders <root> and <addon-dir>; the
# installer fills them in.
set -u

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
CHECK=0
while [ $# -gt 0 ]; do
  case "$1" in
    --check) CHECK=1; shift ;;
    --root) ROOT="$2"; shift 2 ;;
    *) echo "usage: gen-adapters.sh [--check] [--root <dir>]" >&2; exit 2 ;;
  esac
done

# Procedures that also get a Claude Code subagent, with the tools it may use
# ("" = inherit every tool, which a browser check needs).
agent_tools() {
  case "$1" in
    ui-check) echo "" ;;
    ticket-gap-analysis) echo "Bash, Read, Grep, Glob" ;;
    *) return 1 ;;
  esac
}

fm_value() { # fm_value <file> <key>: value of a front-matter key
  awk -v k="$2" 'NR==1 && $0!="---" {exit} NR>1 && $0=="---" {exit} NR>1 && index($0, k ": ")==1 {print substr($0, length(k)+3); exit}' "$1"
}

yaml_quote() { # a YAML double-quoted scalar
  printf '"%s"' "$(printf '%s' "$1" | sed -e 's/\\/\\\\/g' -e 's/"/\\"/g')"
}

body() { # the wrapper body, identical for every wrapper kind
  printf 'Follow <root>/core/procedures/%s.md exactly. Then, if <addon-dir>/%s.local.md exists, follow it too.\n' "$1" "$1"
}

generate() { # generate <out dir>
  local out="$1" f name desc tools
  mkdir -p "$out/skills" "$out/commands" "$out/agents"
  for f in "$ROOT"/core/procedures/*.md; do
    [ -f "$f" ] || continue
    name="$(basename "$f" .md)"
    desc="$(yaml_quote "$(fm_value "$f" description)")"
    mkdir -p "$out/skills/$name"
    { printf -- '---\nname: %s\ndescription: %s\n---\n\n' "$name" "$desc"; body "$name"; } \
      > "$out/skills/$name/SKILL.md"
    if [ "$(fm_value "$f" command)" = "true" ]; then
      { printf -- '---\ndescription: %s\n---\n\n' "$desc"; body "$name"
        printf '\nWhat to apply it to: $ARGUMENTS\n'; } > "$out/commands/$name.md"
    fi
    if tools="$(agent_tools "$name")"; then
      { printf -- '---\nname: %s\ndescription: %s\n' "$name" "$desc"
        [ -n "$tools" ] && printf 'tools: %s\n' "$tools"
        printf -- '---\n\n'; body "$name"; } > "$out/agents/$name.md"
    fi
  done
}

DEST="$ROOT/adapters/claude-code"
if [ "$CHECK" -eq 1 ]; then
  tmp="$(mktemp -d "${TMPDIR:-/tmp}/aiwf-gen.XXXXXX")"
  trap 'rm -rf "$tmp"' EXIT
  generate "$tmp"
  rc=0
  for kind in skills commands agents; do
    if ! diff -r "$tmp/$kind" "$DEST/$kind" > "$tmp/diff.txt" 2>&1; then
      sed "s#$tmp/##; s#$DEST/##" "$tmp/diff.txt"
      rc=1
    fi
  done
  [ "$rc" -eq 0 ] || echo "adapters are out of date: run scripts/gen-adapters.sh" >&2
  exit "$rc"
fi

rm -rf "$DEST/skills" "$DEST/commands" "$DEST/agents"
generate "$DEST"
echo "generated wrappers in ${DEST#"$ROOT"/}"
