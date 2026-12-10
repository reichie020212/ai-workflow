# Rule: git

- **Never commit on the default branch or the branch you will merge into.** Work on a branch named for the task. If HEAD is on the default branch, stop and ask.
  **Why:** a commit on the shared branch skips every review and test gate at once.
- **Follow the user's commit rules:** message prefix (for example `feat:`, `fix:`, `docs:`), signing, sign-off, author identity, trailers. Keep them in your notes or the instructions file. Leave out attribution lines a tool injects by default unless the user wants them.
  **Why:** the history outlives the conversation, and it carries the user's name.
- **Never skip hooks** (`--no-verify`) or disable a check to get a commit through. Fix what the hook found.
  **Why:** a skipped hook moves the failure somewhere slower and more public.
- **Run the formatter, linter and hooks on the files you changed before each commit,** through the project's own commands.
- **Never rewrite history someone else depends on:** no force-push to a branch you don't own, no amending merged commits. Force-push your own unmerged branch only when you must, and say so.
- **Don't switch branches, stash or reset under running work** (a test run, a reviewer reading the tree, a dev server). Read another revision with `git show <ref>:<path>` instead.
  **Why:** the running work silently measures a different tree from the one it reports on.
- **Worktrees are opt-in.** Use one only when the work needs isolation (parallel agents, a throwaway experiment) and the user agreed. One task per worktree; remove it when the work is merged.
