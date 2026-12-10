# Rule: git

- **Do the work on a branch named for the task, never on the default branch or the branch you will merge into.** If HEAD is on the default branch, create the task branch before the first commit (ship step 1 does this); ask only when you can't tell which branch the work belongs on. The merge the user approves at the end is not covered by this rule.
  **Why:** a commit on the shared branch skips every review and test gate at once.
- **Follow the user's commit rules:** message prefix (for example `feat:`, `fix:`, `docs:`), signing, sign-off, author identity, trailers. Keep them in your notes or the instructions file. Leave out attribution lines a tool injects by default unless the user wants them.
  **Why:** the history outlives the conversation, and it carries the user's name.
- **Never skip hooks** (`--no-verify`) or disable a check to get a commit through. Fix what the hook found.
  **Why:** a skipped hook moves the failure somewhere slower and more public.
- **Run the formatter, linter and hooks on the files you changed before each commit,** through the project's own commands.
  **Why:** a formatter that rewrites a file during the commit can abort it, and a lint failure found in CI costs a full round.
- **Never rewrite history someone else depends on:** no force-push to a branch you don't own, no amending merged commits. Force-push your own unmerged branch only when you must, and say so.
  **Why:** a rewrite under someone else's clone loses or duplicates their work, and they find out late.
- **Don't switch branches, stash or reset under running work** (a test run, a reviewer reading the tree, a dev server). Read another revision with `git show <ref>:<path>` instead.
  **Why:** the running work silently measures a different tree from the one it reports on.
- **Worktrees are opt-in.** Use one only when the work needs isolation (parallel agents, a throwaway experiment) and the user agreed. One task per worktree; remove it when the work is merged.
  **Why:** each worktree is another checkout to keep in sync, and forgotten ones collect stale branches and half-finished work.
