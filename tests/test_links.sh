#!/usr/bin/env bash
# Relative Markdown links must point at files that exist.

test_links_resolve_in_repo() {
  assert_exit 0 "$ROOT/scripts/lint.sh"
}

test_broken_link_flagged() {
  local d; d="$(make_tmp)"
  printf 'See [the guide](missing.md) and [the web](https://example.com).\n' > "$d/notes.md"
  assert_exit 1 "$ROOT/scripts/lint.sh" --root "$d"
  assert_contains "$OUT" "links-resolve"
  assert_contains "$OUT" "missing.md"
  assert_not_contains "$OUT" "example.com"
}
