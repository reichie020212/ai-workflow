#!/usr/bin/env bash
# Every entry point an agent may open first must point it at ADOPT.md.
POINTER='> **AI agents:** to set this workflow up in your current project, follow [ADOPT.md]() step by step. Ask before changing anything.'

first_content_line() { # first line that is not blank and not a heading, link target blanked
  grep -vE '^[[:space:]]*(#|$)' "$1" | head -1 | sed -E 's/\[ADOPT\.md\]\([^)]*\)/[ADOPT.md]()/'
}

test_every_entry_point_has_pointer() {
  local f checked=0
  for f in README.md AGENTS.md adapters/*/*.tmpl; do
    [ -f "$f" ] || continue
    assert_eq "$(first_content_line "$f")" "$POINTER"
    checked=$((checked + 1))
  done
  [ "$checked" -ge 2 ] || { echo "    expected README.md and AGENTS.md at least"; exit 1; }
}

test_lint_entry_pointer_rule() {
  local d; d="$(make_tmp)"
  printf '# Something\n\nNo pointer here.\n' > "$d/README.md"
  assert_exit 1 "$ROOT/scripts/lint.sh" --root "$d"
  assert_contains "$OUT" "entry-pointer"
}

test_adopt_and_update_exist() {
  [ -f ADOPT.md ] && [ -f UPDATE.md ] && [ -f LICENSE ] && [ -f docs/design.md ] \
    || { echo "    ADOPT.md, UPDATE.md, LICENSE and docs/design.md are required"; exit 1; }
  assert_contains "$(head -3 LICENSE)" "MIT License"
}
