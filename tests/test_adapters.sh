#!/usr/bin/env bash
# The Claude Code wrappers are generated from the procedures and stay in step with them.

GEN="$ROOT/scripts/gen-adapters.sh"
CC="adapters/claude-code"

fm() { # fm <file> <key>: raw front-matter value
  awk -v k="$2" 'NR==1 && $0!="---" {exit} NR>1 && $0=="---" {exit} NR>1 && index($0, k ": ")==1 {print substr($0, length(k)+3); exit}' "$1"
}
unquote() { # strip YAML double quotes and unescape \" and \\
  printf '%s' "$1" | sed -E 's/^"(.*)"$/\1/; s/\\"/"/g; s/\\\\/\\/g'
}

test_generated_adapters_up_to_date() {
  assert_exit 0 "$GEN" --check
}

test_wrapper_per_procedure() {
  local f name
  for f in core/procedures/*.md; do
    name="$(basename "$f" .md)"
    [ -f "$CC/skills/$name/SKILL.md" ] || { echo "    no skill wrapper for $name"; exit 1; }
    if [ "$(fm "$f" command)" = "true" ]; then
      [ -f "$CC/commands/$name.md" ] || { echo "    no command for $name"; exit 1; }
    else
      [ ! -f "$CC/commands/$name.md" ] || { echo "    unexpected command for $name"; exit 1; }
    fi
  done
  assert_eq "$(find "$CC/skills" -name SKILL.md | wc -l | tr -d ' ')" "$(find core/procedures -name '*.md' | wc -l | tr -d ' ')"
  [ -f "$CC/agents/ui-check.md" ] && [ -f "$CC/agents/ticket-gap-analysis.md" ] \
    || { echo "    agent wrappers for ui-check and ticket-gap-analysis are required"; exit 1; }
}

test_wrapper_copies_description() {
  local f name
  for f in core/procedures/*.md; do
    name="$(basename "$f" .md)"
    assert_eq "$(unquote "$(fm "$CC/skills/$name/SKILL.md" description)")" "$(fm "$f" description)"
    assert_eq "$(fm "$CC/skills/$name/SKILL.md" name)" "$name"
  done
}

test_wrapper_body_points_at_procedure() {
  assert_contains "$(cat "$CC/skills/ship/SKILL.md")" \
    'Follow <root>/core/procedures/ship.md exactly. Then, if <addon-dir>/ship.local.md exists, follow it too.'
}

test_description_with_quotes_is_escaped() {
  local d; d="$(make_tmp)"
  mkdir -p "$d/core/procedures"
  printf -- '---\nname: q\ndescription: Say "hi": then go\\back.\nkit: developer\nneeds: []\ncommand: true\n---\n\n# q\n' > "$d/core/procedures/q.md"
  assert_exit 0 "$GEN" --root "$d"
  assert_eq "$(fm "$d/$CC/skills/q/SKILL.md" description)" '"Say \"hi\": then go\\back."'
  assert_eq "$(unquote "$(fm "$d/$CC/skills/q/SKILL.md" description)")" 'Say "hi": then go\back.'
}

test_check_detects_drift() {
  local d; d="$(make_tmp)"
  cp -R core adapters "$d/"
  assert_exit 0 "$GEN" --check --root "$d"
  printf 'edited\n' >> "$d/$CC/skills/ship/SKILL.md"
  assert_exit 1 "$GEN" --check --root "$d"
  assert_contains "$OUT" "skills/ship/SKILL.md"
}

test_check_detects_stale_wrapper() {
  local d; d="$(make_tmp)"
  cp -R core adapters "$d/"
  rm "$d/core/procedures/adr-sync.md"
  assert_exit 1 "$GEN" --check --root "$d"
}

test_templates_exist_with_block() {
  local t
  for t in "$CC/CLAUDE.md.tmpl" adapters/codex/AGENTS.md.tmpl adapters/gemini/GEMINI.md.tmpl; do
    [ -f "$t" ] || { echo "    missing $t"; exit 1; }
    assert_eq "$(grep -c '^<!-- ai-workflow:begin -->$' "$t")" "1"
    assert_eq "$(grep -c '^<!-- ai-workflow:end -->$' "$t")" "1"
  done
}

