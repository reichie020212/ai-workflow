#!/usr/bin/env bash
# doctor.sh confirms an install is whole, and names what is broken.

installed_project() {
  local d; d="$(make_tmp)"; mkdir -p "$d/home"
  HOME="$d/home" "$ROOT/scripts/install.sh" --kit developer --tool claude-code --project "$d" --yes >/dev/null 2>&1
  printf '%s\n' "$d"
}

test_doctor_ok_after_install() {
  local d; d="$(installed_project)"
  mkdir -p "$d/.ai-workflow.local" && printf 'extra\n' > "$d/.ai-workflow.local/ship.local.md"
  HOME="$d/home" assert_exit 0 "$ROOT/scripts/doctor.sh" --project "$d"
  assert_contains "$OUT" "ok"
  assert_not_contains "$OUT" "FAIL"
  assert_contains "$OUT" "ship.local.md"
  assert_contains "$OUT" "WARN"   # no third-party skills in the fake HOME
  assert_contains "$OUT" "superpowers"
}

test_doctor_fails_on_missing_file() {
  local d; d="$(installed_project)"
  rm "$d/.ai-workflow/core/procedures/ship.md"
  HOME="$d/home" assert_exit 1 "$ROOT/scripts/doctor.sh" --project "$d"
  assert_contains "$OUT" "FAIL"
  assert_contains "$OUT" "core/procedures/ship.md"
}

test_doctor_fails_on_changed_file() {
  local d; d="$(installed_project)"
  printf 'x\n' >> "$d/.ai-workflow/core/brain.md"
  HOME="$d/home" assert_exit 1 "$ROOT/scripts/doctor.sh" --project "$d"
  assert_contains "$OUT" "core/brain.md"
}

test_doctor_fails_on_duplicate_block() {
  local d; d="$(installed_project)"
  sed -n '/ai-workflow:begin/,/ai-workflow:end/p' "$d/CLAUDE.md" >> "$d/CLAUDE.md"
  HOME="$d/home" assert_exit 1 "$ROOT/scripts/doctor.sh" --project "$d"
  assert_contains "$OUT" "block"
}

test_doctor_fails_without_lock() {
  local d; d="$(make_tmp)"
  assert_exit 1 "$ROOT/scripts/doctor.sh" --project "$d"
  assert_contains "$OUT" "installed.lock"
}

test_doctor_finds_pinned_third_party() {
  local d; d="$(installed_project)"
  mkdir -p "$d/home/.claude/plugins/cache/claude-plugins-official/superpowers/7.0.2"
  HOME="$d/home" assert_exit 0 "$ROOT/scripts/doctor.sh" --project "$d"
  assert_contains "$OUT" "ok   third-party superpowers 7.0.2"
}

test_doctor_fails_when_an_import_dangles() {
  local d c; d="$(make_tmp)"; mkdir -p "$d/home"
  c="$(mktemp -d "${TMPDIR:-/tmp}/aiwf-clone.XXXXXX")/clone"   # no space: user installs refuse one
  copy_clone "$c"
  HOME="$d/home" "$c/scripts/install.sh" --kit developer --tool gemini --target user --yes >/dev/null 2>&1
  HOME="$d/home" assert_exit 0 "$ROOT/scripts/doctor.sh" --user
  rm -rf "$c/core"
  HOME="$d/home" assert_exit 1 "$ROOT/scripts/doctor.sh" --user
  assert_contains "$OUT" "core/brain.md"
}

test_doctor_sees_crlf_duplicate_block() {
  local d; d="$(installed_project)"
  sed -n '/ai-workflow:begin/,/ai-workflow:end/p' "$d/CLAUDE.md" | sed 's/$/'"$(printf '\r')"'/' >> "$d/CLAUDE.md"
  HOME="$d/home" assert_exit 1 "$ROOT/scripts/doctor.sh" --project "$d"
}
