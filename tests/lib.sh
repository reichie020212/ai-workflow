#!/usr/bin/env bash
# Assertion helpers for the plain-bash test suite. Each test runs in its own
# subshell, so a failed assertion exits that subshell and marks the test failed.

# assert_exit <code> <cmd...>: run cmd, keep its output in $OUT, check the exit code.
assert_exit() {
  local want="$1"; shift
  OUT="$("$@" 2>&1)"; local got=$?
  if [ "$got" != "$want" ]; then
    printf '    expected exit %s, got %s from: %s\n    output: %s\n' "$want" "$got" "$*" "$OUT"
    exit 1
  fi
}

assert_contains() {
  case "$1" in *"$2"*) ;; *) printf '    expected to find: %s\n    in: %s\n' "$2" "$1"; exit 1 ;; esac
}

assert_not_contains() {
  case "$1" in *"$2"*) printf '    did not expect: %s\n    in: %s\n' "$2" "$1"; exit 1 ;; *) ;; esac
}

assert_eq() {
  [ "$1" = "$2" ] || { printf '    expected: %s\n    got:      %s\n' "$2" "$1"; exit 1; }
}

assert_file_eq() {
  cmp -s "$1" "$2" || { printf '    files differ: %s %s\n' "$1" "$2"; diff "$1" "$2" | head -20; exit 1; }
}

# make_tmp: a fresh temporary directory whose path contains a space.
make_tmp() {
  local base
  base="$(mktemp -d "${TMPDIR:-/tmp}/aiwf.XXXXXX")"
  mkdir "$base/with space"
  printf '%s\n' "$base/with space"
}

# copy_clone <dest>: a copy of this working tree (uncommitted changes included)
# standing in for a user's clone, with no remote.
copy_clone() {
  cp -R "$ROOT" "$1" || { echo "    copy failed"; exit 1; }
  git -C "$1" remote remove origin 2>/dev/null || true
}
