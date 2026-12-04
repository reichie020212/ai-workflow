#!/usr/bin/env bash
# Tests for scripts/lint.sh.
LINT="$ROOT/scripts/lint.sh"

test_lint_flags_sed_i() {
  local d; d="$(make_tmp)"
  mkdir -p "$d/scripts"
  printf '#!/usr/bin/env bash\n%s %s s/a/b/ f\n' "sed" "-i" > "$d/scripts/x.sh"
  assert_exit 1 "$LINT" --root "$d"
  assert_contains "$OUT" "portable-shell"
}
