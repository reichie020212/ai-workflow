#!/usr/bin/env bash
# Every procedure has the front matter and sections the adapter generator needs.

write_proc() { # write_proc <root> <name> <needs> <body>
  mkdir -p "$1/core/procedures"
  printf -- '---\nname: %s\ndescription: Test procedure.\nkit: developer\nneeds: %s\ncommand: false\n---\n\n# %s\n\n%s\n' \
    "$2" "$3" "$2" "$4" > "$1/core/procedures/$2.md"
}
GOOD_BODY='## When to use

x

## Steps

1. x

## Local add-on

If `x.local.md` exists in the local add-on folder, follow it after these steps.'

test_every_procedure_has_shape() {
  local n; n="$(find core/procedures -name '*.md' 2>/dev/null | wc -l | tr -d ' ')"
  [ "$n" -ge 1 ] || { echo "    no procedures in core/procedures"; exit 1; }
  assert_exit 0 "$ROOT/scripts/lint.sh"
}

test_good_procedure_passes() {
  local d; d="$(make_tmp)"
  write_proc "$d" good "[]" "$GOOD_BODY"
  assert_exit 0 "$ROOT/scripts/lint.sh" --root "$d"
}

test_missing_section_flagged() {
  local d; d="$(make_tmp)"
  write_proc "$d" nosteps "[]" "## When to use

x

## Local add-on

y"
  assert_exit 1 "$ROOT/scripts/lint.sh" --root "$d"
  assert_contains "$OUT" "procedure-shape"
  assert_contains "$OUT" "## Steps"
}

test_name_must_match_file() {
  local d; d="$(make_tmp)"
  write_proc "$d" right "[]" "$GOOD_BODY"
  sed 's/^name: right$/name: wrong/' "$d/core/procedures/right.md" > "$d/x" && mv "$d/x" "$d/core/procedures/right.md"
  assert_exit 1 "$ROOT/scripts/lint.sh" --root "$d"
  assert_contains "$OUT" "name"
}

test_subagent_procedures_have_fallback() {
  local d; d="$(make_tmp)"
  write_proc "$d" needsub "[subagent]" "$GOOD_BODY"
  assert_exit 1 "$ROOT/scripts/lint.sh" --root "$d"
  assert_contains "$OUT" "Without subagents"
}

test_developer_procedures_present() {
  local p missing=""
  for p in hostile-review address-review interview analyze expert-review handoff ui-check ticket-gap-analysis adr-create adr-sync ship; do
    [ -f "core/procedures/$p.md" ] || missing="$missing $p"
  done
  [ -z "$missing" ] || { echo "    missing:$missing"; exit 1; }
}
