#!/usr/bin/env bash
# Run every tests/test_*.sh. Each test_* function runs in its own subshell.
# Prints "N passed, M failed" and exits non-zero if anything failed.
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
export ROOT
export AI_WORKFLOW_DENYLIST="$ROOT/tests/fixtures/denylist"
passed=0; failed=0
for file in "$ROOT"/tests/test_*.sh; do
  [ -f "$file" ] || continue
  names="$(bash -c ". \"$ROOT/tests/lib.sh\"; . \"$file\"; declare -F" | awk '{print $3}' | grep '^test_')"
  for name in $names; do
    # shellcheck source=/dev/null
    if ( cd "$ROOT" && . "$ROOT/tests/lib.sh" && . "$file" && "$name" ) >/tmp/aiwf-test-out.$$ 2>&1; then
      passed=$((passed + 1))
    else
      failed=$((failed + 1))
      printf 'FAIL %s (%s)\n' "$name" "$(basename "$file")"
      sed 's/^/  /' /tmp/aiwf-test-out.$$
    fi
  done
done
rm -f /tmp/aiwf-test-out.$$
printf '%s passed, %s failed\n' "$passed" "$failed"
[ "$failed" -eq 0 ]
