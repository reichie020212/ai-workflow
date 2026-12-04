#!/usr/bin/env bash
# Helpers shared by install.sh and doctor.sh. Source it; it defines functions only.

fm_value() { # fm_value <file> <key>: value of a front-matter key
  awk -v k="$2" 'NR==1 && $0!="---" {exit} NR>1 && $0=="---" {exit} NR>1 && index($0, k ": ")==1 {print substr($0, length(k)+3); exit}' "$1"
}

fm_list() { # fm_list <file> <key>: the items of a "[a, b, c]" front-matter value, one per line
  fm_value "$1" "$2" | tr -d '[]' | tr ',' '\n' | sed -e 's/^[[:space:]]*//' -e 's/[[:space:]]*$//' | grep -v '^$'
}

third_party() { # third_party <kit file>: "name<TAB>version<TAB>used_by" per pinned item
  awk 'NR==1 && $0!="---" {exit} NR>1 && $0=="---" {exit} NR>1 && /^[[:space:]]*- \{name:/ {print}' "$1" |
    sed -E 's/.*name: ([^,]+),.*version: "([^"]+)".*used_by: \[([^]]*)\].*/\1	\2	\3/'
}

sha256() { # sha256 <file>: the hex digest
  if command -v shasum >/dev/null 2>&1; then shasum -a 256 "$1" | awk '{print $1}'
  else sha256sum "$1" | awk '{print $1}'; fi
}

lock_value() { # lock_value <lock> <key>
  awk -v k="$2=" 'index($0, k)==1 {print substr($0, length(k)+1); exit}' "$1"
}

lock_files() { # lock_files <lock>: "path<TAB>hash" for every file= line (paths may hold spaces)
  sed -n -E 's/^file=(.*) sha256=([0-9a-f]{64})$/\1	\2/p' "$1"
}

instructions_file() { # instructions_file <tool> <target> <project>: the file the marked block goes in
  case "$2:$1" in
    project:claude-code) echo "$3/CLAUDE.md" ;;
    project:gemini) echo "$3/GEMINI.md" ;;
    project:codex|project:copy) echo "$3/AGENTS.md" ;;
    user:claude-code) echo "$HOME/.claude/CLAUDE.md" ;;
    user:gemini) echo "$HOME/.gemini/GEMINI.md" ;;
    user:codex) echo "$HOME/.codex/AGENTS.md" ;;
    *) return 1 ;;
  esac
}

user_config_dir() { echo "$HOME/.config/ai-workflow"; }

# The block markers, also when an editor saved the file with Windows line endings.
CR="$(printf '\r')"
# shellcheck disable=SC2034 # used by the scripts that source this file
BEGIN_RE="^<!-- ai-workflow:begin -->${CR}?\$"
# shellcheck disable=SC2034
END_RE="^<!-- ai-workflow:end -->${CR}?\$"

block_of() { # block_of <file>: the marked block, markers included, line endings normalised
  tr -d '\r' < "$1" | sed -n '/^<!-- ai-workflow:begin -->$/,/^<!-- ai-workflow:end -->$/p'
}

safe_repo_url() { # safe_repo_url <clone>: the origin URL without credentials, or "unknown"
  local url
  url="$(git -C "$1" remote get-url origin 2>/dev/null)" || { echo unknown; return; }
  case "$url" in
    *://*) printf '%s\n' "$url" | sed -E 's#^([A-Za-z][A-Za-z0-9+.-]*://)[^/@]*@#\1#' ;;
    *@*:*) printf '%s\n' "$url" ;;
    *) echo unknown ;;
  esac
}
