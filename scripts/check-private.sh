#!/usr/bin/env bash
# check-private.sh: refuse anything private before it reaches a public repo.
#
# Usage: check-private.sh --staged | --history | --message FILE | PATH...
#   --staged   lines added in the staged diff (pre-commit)
#   --history  every commit's added lines, merge resolutions, file names and
#              messages (pre-push, first publish); binary files are not read
#   --message  a commit message file (commit-msg); # lines are git's comments
#   PATH...    files or directories, every line
#
# Findings print as "<location>: <rule>" where rule is denylist:<line-in-denylist>,
# email, user-path or gitleaks.
# Exit: 0 clean, 1 finding, 2 nothing usable to check (no denylist, a broken
# pattern, a missing path, not a git repo), 3 gitleaks missing or too old.
#
# The denylist is private, so it lives outside the repo: $AI_WORKFLOW_DENYLIST,
# else ~/.config/ai-workflow/denylist. One extended regex per line, matched
# case-insensitively; blank lines and lines starting with # are ignored, and a
# Windows line ending or byte-order mark is stripped.
set -u

DENYLIST="${AI_WORKFLOW_DENYLIST:-$HOME/.config/ai-workflow/denylist}"
EMAIL_RE='[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}'
EMAIL_OK='^(you@example\.com|noreply@github\.com)$'
# Home-directory paths (written so this line does not match itself).
USER_PATH_RE='/U[s]ers/[A-Za-z0-9._-]+|/h[o]me/[a-z_][a-z0-9_-]*|[A-Za-z]:\\U[s]ers\\[A-Za-z0-9._-]+'

usage() { sed -n '4,10p' "$0" | sed 's/^# \{0,1\}//'; exit 2; }
[ $# -gt 0 ] || usage

STREAM="$(mktemp "${TMPDIR:-/tmp}/check-private.XXXXXX")"
PATTERNS="$(mktemp "${TMPDIR:-/tmp}/check-private.XXXXXX")"
trap 'rm -f "$STREAM" "$PATTERNS"' EXIT

# Clean the denylist into "<line number><TAB><pattern>", refusing a broken pattern:
# a pattern grep can't compile would otherwise match nothing and pass everything.
if [ -f "$DENYLIST" ]; then
  n=0
  while IFS= read -r pat || [ -n "$pat" ]; do
    n=$((n + 1))
    pat="${pat%$'\r'}"; pat="${pat#$'\xEF\xBB\xBF'}"
    case "$pat" in ''|'#'*) continue ;; esac
    case "$pat" in *[![:space:]]*) ;; *) continue ;; esac
    grep -iE -- "$pat" </dev/null >/dev/null 2>&1
    if [ $? -gt 1 ]; then
      echo "check-private: denylist line $n is not a valid extended regex: $pat" >&2
      exit 2
    fi
    printf '%s\t%s\n' "$n" "$pat" >> "$PATTERNS"
  done < "$DENYLIST"
fi
if [ ! -s "$PATTERNS" ]; then
  echo "check-private: no usable denylist at $DENYLIST (create it; see examples/denylist.example)" >&2
  exit 2
fi
if ! command -v gitleaks >/dev/null 2>&1; then
  echo "check-private: gitleaks is not installed (brew install gitleaks)" >&2
  exit 3
fi
if ! gitleaks stdin --help >/dev/null 2>&1; then
  echo "check-private: this gitleaks has no 'stdin' command; install a newer one" >&2
  exit 3
fi
case "$1" in
  --staged|--history)
    git rev-parse --git-dir >/dev/null 2>&1 || { echo "check-private: not inside a git repository" >&2; exit 2; } ;;
esac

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
    # In the combined diff of a merge, a line the resolution added starts " +".
    mode == "history" && /^ \+/ { print commit ":" file "\t" substr($0, 3); next }
    /^ / { line++ }
  '
}

case "$1" in
  --staged)
    git diff --cached -U0 --no-color | diff_to_stream staged > "$STREAM" ;;
  --history)
    {
      git log -p --cc --all --no-color --format='commit %H' | diff_to_stream history
      git log --all --no-color --name-only --format='commit %H' |
        awk '/^commit [0-9a-f]+$/ { c = substr($2, 1, 7); next } NF { print c ":(name)\t" $0 }'
      git log --all --no-color --format='commit %H%n%B' |
        awk '/^commit [0-9a-f]{40}$/ { c = substr($2, 1, 7); next } { print c ":(message)\t" $0 }'
    } > "$STREAM" ;;
  --message)
    [ -f "${2:-}" ] || { echo "check-private: no message file '${2:-}'" >&2; exit 2; }
    awk '!/^#/ { print "(message):" NR "\t" $0 }' "$2" > "$STREAM" ;;
  -*) usage ;;
  *)
    for p in "$@"; do
      [ -e "$p" ] || { echo "check-private: no such path: $p" >&2; exit 2; }
    done
    for p in "$@"; do
      find "$p" -type f -not -path '*/.git/*' -print 2>/dev/null | while IFS= read -r f; do
        awk -v f="$f" '{ print f ":" NR "\t" $0 }' "$f"
      done
    done > "$STREAM" ;;
esac

found=0
report() { printf '%s: %s\n' "$1" "$2"; found=1; }

while IFS="$(printf '\t')" read -r n pat; do
  while IFS= read -r hit; do
    report "${hit%%	*}" "denylist:$n"
  done < <(grep -iE -- "$pat" "$STREAM")
done < "$PATTERNS"

# A sign-off trailer carries the committer's own public identity, on purpose.
while IFS= read -r hit; do
  case "${hit#*	}" in Signed-off-by:*) continue ;; esac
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
