# Changelog

One entry per change that alters what an install does. [UPDATE.md](UPDATE.md) reads this file to tell you what changed since your install.

## Unreleased

- **Shared rules** (`core/rules/`): facts, git, reviews, tickets, planning and testing, background work, and messages sent in your name, each with its reason. Every kit now loads the ones it needs, so an update adds them to your instructions file's block.
- **Local mode for personal projects:** `ship` and `hostile-review` can end in a local merge you approve instead of a pull request; `answer-review` has a matching local mode; local mode needs no GitHub CLI, and `ship` names the GitLab equivalents for the pull request steps.
- **A single-note brain** for personal projects (`profiles/template/personal-note.md`); setup asks client, team or personal, and how changes end.

- First version: the private-content gate, the brain, the developer procedures, the installer and the Claude Code adapter.
