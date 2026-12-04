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

scratch_repo() { # scratch_repo <dir>: a git repo with one clean commit
  ( cd "$1" && git init -q && git config user.email you@example.com && git config user.name t \
    && git config commit.gpgsign false && printf 'clean\n' > a.md && git add . && git commit -qm init ) \
    || { echo "    repo setup failed"; exit 1; }
}
TERM_A="acme""-corp"

test_history_scans_commit_messages() {
  local d; d="$(make_tmp)"; scratch_repo "$d"
  ( cd "$d" && printf 'more\n' >> a.md && git commit -qam "fix: per $TERM_A ticket" )
  ( cd "$d" && assert_exit 1 "$GATE" --history && assert_contains "$OUT" "(message)" )
}

test_history_scans_renamed_file_names() {
  local d; d="$(make_tmp)"; scratch_repo "$d"
  ( cd "$d" && git mv a.md "$TERM_A.md" && git commit -qm rename )
  ( cd "$d" && assert_exit 1 "$GATE" --history && assert_contains "$OUT" "(name)" )
}

test_history_scans_merge_resolutions() {
  local d; d="$(make_tmp)"; scratch_repo "$d"
  ( cd "$d" && main="$(git symbolic-ref --short HEAD)" \
    && git checkout -qb side && printf 'side\n' > a.md && git commit -qam side \
    && git checkout -q "$main" && printf 'main\n' > a.md && git commit -qam main \
    && { git merge -q side >/dev/null 2>&1 || true; } \
    && printf 'resolved for %s\n' "$TERM_A" > a.md && git add a.md && git commit -qm merged ) \
    || { echo "    merge setup failed"; exit 1; }
  ( cd "$d" && assert_exit 1 "$GATE" --history )
}

test_message_mode_allows_signoff_email() {
  local d; d="$(make_tmp)"
  printf 'feat: thing\n\nSigned-off-by: T <t@%s>\n# a git comment with %s\n' "corp.example.org" "$TERM_A" > "$d/msg"
  assert_exit 0 "$GATE" --message "$d/msg"
  printf 'feat: for %s\n' "$TERM_A" > "$d/msg2"
  assert_exit 1 "$GATE" --message "$d/msg2"
  printf 'feat: mail bob@%s\n' "corp.example.org" > "$d/msg3"
  assert_exit 1 "$GATE" --message "$d/msg3"
}

test_crlf_and_bom_denylist_still_match() {
  local d f; d="$(make_tmp)"; f="$(leak_file "$d")"
  printf '\357\273\277%s\r\n' "$TERM_A" > "$d/deny"
  AI_WORKFLOW_DENYLIST="$d/deny" assert_exit 1 "$GATE" "$f"
}

test_invalid_pattern_refuses() {
  local d; d="$(make_tmp)"
  printf 'zzz(\n' > "$d/deny"
  AI_WORKFLOW_DENYLIST="$d/deny" assert_exit 2 "$GATE" tests/fixtures/clean.md
}

test_missing_path_refuses() {
  assert_exit 2 "$GATE" tests/fixtures/no-such-file.md
}

test_history_outside_a_repo_refuses() {
  local d; d="$(make_tmp)"
  ( cd "$d" && GIT_CEILING_DIRECTORIES="$(dirname "$d")" assert_exit 2 "$GATE" --history )
}

test_user_path_variants() {
  local d; d="$(make_tmp)"
  printf 'cd %s%s/bob\n' "/ho" "me" > "$d/a.md"
  assert_exit 1 "$GATE" "$d/a.md"
  printf 'C:%sUs%sers%sbob%sx\n' '\' '' '\' '\' > "$d/b.md"
  assert_exit 1 "$GATE" "$d/b.md"
}
