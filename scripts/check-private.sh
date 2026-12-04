#!/usr/bin/env bash
# check-private.sh: refuse anything private before it reaches a public repo.
#
# Usage: check-private.sh --staged | --history | PATH...
#   --staged   lines added in the staged diff (pre-commit)
#   --history  lines added anywhere in the git history (pre-push, first publish)
#   PATH...    files or directories, every line
#
# Findings print as "<location>: <rule>" where rule is denylist:<line-in-denylist>,
# email, user-path or gitleaks.
# Exit: 0 clean, 1 finding, 2 no usable denylist, 3 gitleaks missing.
#
# The denylist is private, so it lives outside the repo: $AI_WORKFLOW_DENYLIST,
# else ~/.config/ai-workflow/denylist. One extended regex per line, matched
# case-insensitively; blank lines and lines starting with # are ignored.
set -u

DENYLIST="${AI_WORKFLOW_DENYLIST:-$HOME/.config/ai-workflow/denylist}"
EMAIL_RE='[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}'
EMAIL_OK='^(you@example\.com|noreply@github\.com)$'
# Home-directory paths (written so this line does not match itself).
USER_PATH_RE='/U[s]ers/[A-Za-z0-9._-]+|/h[o]me/[a-z_][a-z0-9_-]*/'

usage() { sed -n '4,8p' "$0" | sed 's/^# \{0,1\}//'; exit 2; }
[ $# -gt 0 ] || usage

if [ ! -s "$DENYLIST" ] || ! grep -qvE '^[[:space:]]*(#|$)' "$DENYLIST"; then
  echo "check-private: no usable denylist at $DENYLIST (create it; see examples/denylist.example)" >&2
  exit 2
fi
if ! command -v gitleaks >/dev/null 2>&1; then
  echo "check-private: gitleaks is not installed (brew install gitleaks)" >&2
  exit 3
fi

STREAM="$(mktemp "${TMPDIR:-/tmp}/check-private.XXXXXX")"
trap 'rm -f "$STREAM"' EXIT

# Build a stream of "<location><TAB><text>" lines from git diff output:
# location is "<commit>:<file>" (history) or "<file>:<line>" (staged).
diff_to_stream() {
  awk -v mode="$1" '
    /^commit [0-9a-f]+$/ { commit = substr($2, 1, 7); next }
    /^\+\+\+ / { file = substr($0, 7); next }
    /^@@ / { split($3, a, ","); line = substr(a[1], 2) + 0; next }
    /^\+/ {
      loc = (mode == "history") ? commit ":" file : file ":" line
      print loc "\t" substr($0, 2); line++; next
    }
    /^ / { line++ }
  '
}

case "$1" in
  --staged)
    git diff --cached -U0 --no-color | diff_to_stream staged > "$STREAM" ;;
  --history)
    git log -p --all --no-color --format='commit %H' | diff_to_stream history > "$STREAM" ;;
  -*) usage ;;
  *)
    for p in "$@"; do
      find "$p" -type f -not -path '*/.git/*' -print 2>/dev/null | while IFS= read -r f; do
        awk -v f="$f" '{ print f ":" NR "\t" $0 }' "$f"
      done
    done > "$STREAM" ;;
esac

found=0
report() { printf '%s: %s\n' "$1" "$2"; found=1; }

n=0
while IFS= read -r pat || [ -n "$pat" ]; do
  n=$((n + 1))
  case "$pat" in ''|'#'*) continue ;; esac
  while IFS= read -r hit; do
    report "${hit%%	*}" "denylist:$n"
  done < <(grep -iE -- "$pat" "$STREAM")
done < "$DENYLIST"

while IFS= read -r hit; do
  if printf '%s\n' "${hit#*	}" | grep -oE "$EMAIL_RE" | grep -qvE "$EMAIL_OK"; then
    report "${hit%%	*}" email
  fi
done < <(grep -E -- "$EMAIL_RE" "$STREAM")

while IFS= read -r hit; do
  report "${hit%%	*}" user-path
done < <(grep -E -- "$USER_PATH_RE" "$STREAM")

if ! cut -f2- "$STREAM" | gitleaks stdin --no-banner --log-level error >/dev/null 2>&1; then
  report "(content)" gitleaks
fi

exit "$found"
