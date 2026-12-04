#!/usr/bin/env bash
# Tests for scripts/check-private.sh. Leak samples are built at runtime from
# split strings, so this file itself never matches the gate.
GATE="$ROOT/scripts/check-private.sh"

leak_file() { # leak_file <dir>: writes a file with a denylisted term, prints its path
  printf 'We worked for %s%s last year.\n' "acme" "-corp" > "$1/leak.md"
  printf '%s\n' "$1/leak.md"
}

test_missing_denylist_refuses() {
  AI_WORKFLOW_DENYLIST=/nonexistent assert_exit 2 "$GATE" tests/fixtures/clean.md
}

test_empty_denylist_refuses() {
  local d; d="$(make_tmp)"
  printf '# only a comment\n\n' > "$d/deny"
  AI_WORKFLOW_DENYLIST="$d/deny" assert_exit 2 "$GATE" tests/fixtures/clean.md
}

test_denylisted_term_fails() {
  local d f; d="$(make_tmp)"; f="$(leak_file "$d")"
  assert_exit 1 "$GATE" "$f"
  assert_contains "$OUT" "leak.md:1: denylist"
}

test_email_fails_except_placeholder() {
  local d; d="$(make_tmp)"
  printf 'mail %s@%s\n' "bob" "corp.example.org" > "$d/a.md"
  assert_exit 1 "$GATE" "$d/a.md"
  assert_contains "$OUT" "a.md:1: email"
  printf 'mail you@example.com\n' > "$d/b.md"
  assert_exit 0 "$GATE" "$d/b.md"
}

test_user_path_fails() {
  local d; d="$(make_tmp)"
  printf 'see %s%s/someone/x\n' "/Us" "ers" > "$d/p.md"
  assert_exit 1 "$GATE" "$d/p.md"
  assert_contains "$OUT" "p.md:1: user-path"
}

test_clean_passes() {
  assert_exit 0 "$GATE" tests/fixtures/clean.md
}

test_path_with_space() {
  local d f; d="$(make_tmp)"; f="$(leak_file "$d")"
  case "$f" in *" "*) ;; *) echo "    fixture path has no space"; exit 1 ;; esac
  assert_exit 1 "$GATE" "$f"
}

test_history_scan_finds_removed_leak() {
  local d; d="$(make_tmp)"
  ( cd "$d" && git init -q && git config user.email you@example.com && git config user.name t \
    && git config commit.gpgsign false \
    && leak_file "$d" >/dev/null && git add . && git commit -qm leak \
    && git rm -q leak.md && git commit -qm "remove leak" ) || { echo "    repo setup failed"; exit 1; }
  ( cd "$d" && assert_exit 1 "$GATE" --history && assert_contains "$OUT" "leak.md" )
}

test_secret_fails() {
  local d; d="$(make_tmp)"
  printf 'token = "%s%s"\n' "ghp_" "a8Kd93LxQw2Zr7Vn5Bt1Yp4Hm6Jc0Gs8Fe3D" > "$d/s.md"
  assert_exit 1 "$GATE" "$d/s.md"
  assert_contains "$OUT" "gitleaks"
}
