#!/usr/bin/env bash
# install.sh puts a kit into a project, shows its plan first, and never loses the user's own text.

INSTALL="$ROOT/scripts/install.sh"

proj() { # a fake project (path with a space) with its own HOME
  local d; d="$(make_tmp)"
  mkdir -p "$d/home"
  printf '%s\n' "$d"
}
tree_listing() { (cd "$1" && find . -print | sort && find . -type f -exec cksum {} + | sort); }

test_dry_run_writes_nothing() {
  local d before; d="$(proj)"
  printf 'my rules\n' > "$d/CLAUDE.md"
  before="$(tree_listing "$d")"
  HOME="$d/home" assert_exit 0 "$INSTALL" --kit developer --tool claude-code --project "$d" --dry-run
  assert_eq "$(tree_listing "$d")" "$before"
  assert_contains "$OUT" ".ai-workflow/core/procedures/ship.md"
  assert_contains "$OUT" ".claude/skills/ship/SKILL.md"
  assert_contains "$OUT" ".claude/commands/ship.md"
  assert_contains "$OUT" "CLAUDE.md"
  assert_contains "$OUT" ".ai-workflow/installed.lock"
}

test_no_yes_writes_nothing() {
  local d before; d="$(proj)"
  before="$(tree_listing "$d")"
  HOME="$d/home" assert_exit 0 "$INSTALL" --kit developer --tool claude-code --project "$d"
  assert_eq "$(tree_listing "$d")" "$before"
  assert_contains "$OUT" "--yes"
}

test_install_writes_kit_and_wrappers() {
  local d; d="$(proj)"
  HOME="$d/home" assert_exit 0 "$INSTALL" --kit developer --tool claude-code --project "$d" --yes
  assert_file_eq "$d/.ai-workflow/core/procedures/ship.md" "$ROOT/core/procedures/ship.md"
  assert_contains "$(cat "$d/.claude/skills/ship/SKILL.md")" \
    'Follow .ai-workflow/core/procedures/ship.md exactly. Then, if .ai-workflow.local/ship.local.md exists, follow it too.'
  assert_not_contains "$(cat "$d/.claude/agents/ui-check.md")" '<root>'
  assert_contains "$(cat "$d/CLAUDE.md")" '@.ai-workflow/core/brain.md'
  assert_not_contains "$(cat "$d/CLAUDE.md")" '{{FILES}}'
  assert_not_contains "$(cat "$d/CLAUDE.md")" 'AI agents:'
}

test_existing_claude_md_preserved() {
  local d; d="$(proj)"
  printf '# My project\n\nmy own rule, with a $dollar & an ampersand\n' > "$d/CLAUDE.md"
  cp "$d/CLAUDE.md" "$d/orig"
  HOME="$d/home" assert_exit 0 "$INSTALL" --kit developer --tool claude-code --project "$d" --yes
  head -c "$(wc -c < "$d/orig")" "$d/CLAUDE.md" > "$d/prefix"
  assert_file_eq "$d/prefix" "$d/orig"
  printf 'text after the block\n' >> "$d/CLAUDE.md"
  cp "$d/CLAUDE.md" "$d/before2"
  HOME="$d/home" assert_exit 0 "$INSTALL" --kit developer --tool claude-code --project "$d" --yes
  assert_file_eq "$d/CLAUDE.md" "$d/before2"
}

test_reinstall_idempotent() {
  local d; d="$(proj)"
  HOME="$d/home" assert_exit 0 "$INSTALL" --kit developer --tool claude-code --project "$d" --yes
  HOME="$d/home" assert_exit 0 "$INSTALL" --kit developer --tool claude-code --project "$d" --yes
  assert_eq "$(grep -c 'ai-workflow:begin' "$d/CLAUDE.md")" "1"
  assert_eq "$(grep -c 'ai-workflow:end' "$d/CLAUDE.md")" "1"
}

test_backup_made() {
  local d; d="$(proj)"
  printf 'original\n' > "$d/CLAUDE.md"
  HOME="$d/home" assert_exit 0 "$INSTALL" --kit developer --tool claude-code --project "$d" --yes
  local b; b="$(find "$d/.ai-workflow-backup" -name CLAUDE.md | head -1)"
  [ -n "$b" ] || { echo "    no backup of CLAUDE.md"; exit 1; }
  assert_eq "$(cat "$b")" "original"
}

test_lock_written() {
  local d lock; d="$(proj)"
  HOME="$d/home" assert_exit 0 "$INSTALL" --kit developer --tool claude-code --project "$d" --yes
  lock="$(cat "$d/.ai-workflow/installed.lock")"
  assert_contains "$lock" "kit=developer"
  assert_contains "$lock" "tool=claude-code"
  assert_contains "$lock" "target=project"
  assert_contains "$lock" "mode=vendored"
  assert_contains "$lock" "commit=$(git -C "$ROOT" rev-parse HEAD)"
  assert_contains "$lock" "file=.ai-workflow/core/procedures/ship.md sha256="
}

test_update_stops_on_local_edit() {
  local d; d="$(proj)"
  HOME="$d/home" assert_exit 0 "$INSTALL" --kit developer --tool claude-code --project "$d" --yes
  printf 'my local edit\n' >> "$d/.ai-workflow/core/procedures/ship.md"
  cp "$d/.ai-workflow/core/procedures/ship.md" "$d/edited"
  HOME="$d/home" assert_exit 1 "$INSTALL" --update --project "$d" --yes
  assert_contains "$OUT" "my local edit"
  assert_contains "$OUT" ".ai-workflow/core/procedures/ship.md"
  assert_file_eq "$d/.ai-workflow/core/procedures/ship.md" "$d/edited"
}

test_update_reads_kit_and_tool_from_lock() {
  local d; d="$(proj)"
  HOME="$d/home" assert_exit 0 "$INSTALL" --kit developer --tool gemini --project "$d" --yes
  HOME="$d/home" assert_exit 0 "$INSTALL" --update --project "$d" --yes
  assert_eq "$(grep -c 'ai-workflow:begin' "$d/GEMINI.md")" "1"
  [ ! -f "$d/CLAUDE.md" ] || { echo "    update switched tools"; exit 1; }
}

test_copy_mode_inlines_kit() {
  local d; d="$(proj)"
  HOME="$d/home" assert_exit 0 "$INSTALL" --kit developer --tool copy --project "$d" --yes
  assert_contains "$(cat "$d/AGENTS.md")" "$(sed -n '10p' "$ROOT/core/procedures/ship.md")"
  assert_contains "$(cat "$d/.ai-workflow/installed.lock")" "mode=copy"
}

test_codex_lists_files() {
  local d; d="$(proj)"
  HOME="$d/home" assert_exit 0 "$INSTALL" --kit developer --tool codex --project "$d" --yes
  assert_contains "$(cat "$d/AGENTS.md")" '`.ai-workflow/core/brain.md`'
}

test_user_target_references_clone() {
  local d; d="$(proj)"
  HOME="$d/home" assert_exit 0 "$INSTALL" --kit developer --tool claude-code --target user --yes
  assert_contains "$(cat "$d/home/.claude/skills/ship/SKILL.md")" "Follow $ROOT/core/procedures/ship.md exactly."
  assert_contains "$(cat "$d/home/.claude/CLAUDE.md")" "@$ROOT/core/brain.md"
  assert_contains "$(cat "$d/home/.config/ai-workflow/installed.lock")" "mode=reference"
}

test_bad_arguments_refused() {
  local d; d="$(proj)"
  HOME="$d/home" assert_exit 2 "$INSTALL" --kit nosuchkit --tool claude-code --project "$d"
  HOME="$d/home" assert_exit 2 "$INSTALL" --kit developer --tool nosuchtool --project "$d"
}

test_reinstall_without_changes_writes_nothing() {
  local d; d="$(proj)"
  HOME="$d/home" assert_exit 0 "$INSTALL" --kit developer --tool claude-code --project "$d" --yes
  cp "$d/.ai-workflow/installed.lock" "$d/lock1"
  HOME="$d/home" assert_exit 0 "$INSTALL" --kit developer --tool claude-code --project "$d" --yes
  assert_contains "$OUT" "Already up to date."
  assert_file_eq "$d/.ai-workflow/installed.lock" "$d/lock1"
}

test_reinstall_block_on_first_line_is_quiet() {
  local d; d="$(proj)"
  HOME="$d/home" assert_exit 0 "$INSTALL" --kit developer --tool claude-code --project "$d" --yes
  HOME="$d/home" assert_exit 0 "$INSTALL" --kit developer --tool claude-code --project "$d" --dry-run
  assert_not_contains "$OUT" "illegal"
  assert_not_contains "$OUT" "invalid"
}

test_plan_shows_diff_of_changed_existing_file() {
  local d; d="$(proj)"
  printf 'my rules\n' > "$d/CLAUDE.md"
  HOME="$d/home" assert_exit 0 "$INSTALL" --kit developer --tool claude-code --project "$d" --dry-run
  assert_contains "$OUT" "+<!-- ai-workflow:begin -->"
}

test_crlf_instructions_file_keeps_one_block() {
  local d; d="$(proj)"
  HOME="$d/home" assert_exit 0 "$INSTALL" --kit developer --tool claude-code --project "$d" --yes
  sed 's/$/'"$(printf '\r')"'/' "$d/CLAUDE.md" > "$d/crlf" && mv "$d/crlf" "$d/CLAUDE.md"
  HOME="$d/home" assert_exit 0 "$INSTALL" --kit developer --tool claude-code --project "$d" --yes
  assert_eq "$(grep -c 'ai-workflow:begin' "$d/CLAUDE.md")" "1"
}

test_edit_inside_block_stops_install() {
  local d; d="$(proj)"
  HOME="$d/home" assert_exit 0 "$INSTALL" --kit developer --tool copy --project "$d" --yes
  awk '{print} /ai-workflow:begin/ {print "MY TEAM RULE"}' "$d/AGENTS.md" > "$d/x" && mv "$d/x" "$d/AGENTS.md"
  cp "$d/AGENTS.md" "$d/edited"
  HOME="$d/home" assert_exit 1 "$INSTALL" --update --project "$d" --yes
  assert_contains "$OUT" "MY TEAM RULE"
  assert_file_eq "$d/AGENTS.md" "$d/edited"
}

test_missing_option_value_does_not_hang() {
  local d; d="$(proj)"
  HOME="$d/home" assert_exit 2 "$INSTALL" --kit developer --tool
  assert_exit 2 "$ROOT/scripts/doctor.sh" --project
}

test_edit_stop_diff_shows_the_users_change_as_added() {
  local d; d="$(proj)"
  HOME="$d/home" assert_exit 0 "$INSTALL" --kit developer --tool claude-code --project "$d" --yes
  printf 'my local edit\n' >> "$d/.ai-workflow/core/brain.md"
  HOME="$d/home" assert_exit 1 "$INSTALL" --update --project "$d" --yes
  assert_contains "$OUT" "+my local edit"
}

test_lock_repo_has_no_credentials_or_local_path() {
  local d c; d="$(proj)"; c="$d/clone"
  copy_clone "$c"
  git -C "$c" remote add origin "https://user:secret@""example.com/org/ai-workflow.git"
  HOME="$d/home" assert_exit 0 "$c/scripts/install.sh" --kit developer --tool claude-code --project "$d" --yes
  assert_contains "$(cat "$d/.ai-workflow/installed.lock")" "repo=https://example.com/org/ai-workflow.git"
  git -C "$c" remote remove origin
  rm -rf "$d/.ai-workflow" "$d/.claude" "$d/CLAUDE.md"
  HOME="$d/home" assert_exit 0 "$c/scripts/install.sh" --kit developer --tool claude-code --project "$d" --yes
  assert_contains "$(cat "$d/.ai-workflow/installed.lock")" "repo=unknown"
}

test_user_install_refuses_clone_path_with_space_for_imports() {
  local d c; d="$(proj)"; c="$d/my clone"
  copy_clone "$c"
  HOME="$d/home" assert_exit 2 "$c/scripts/install.sh" --kit developer --tool claude-code --target user
  assert_contains "$OUT" "space"
}
