# End-to-end adoption check

Does an AI agent that has never seen this repo set it up correctly, given only one sentence? Run on 4 Dec 2026 with Claude Code 2.1.336, the session on the Sonnet model, in a fresh folder holding `git init` and a two-line `CLAUDE.md` of the user's own.

## What the agent was told

> Set up my AI workflow from `<clone>`. Follow its ADOPT.md.

It ran headless, with read-only tools in the first turn and the installer and doctor allowed after that. Its answers came back as the user's next message.

## What it did

1. **Looked first, changed nothing.** It read ADOPT.md, found the project's `CLAUDE.md` and no `.claude/`, `AGENTS.md`, `GEMINI.md` or lock, recognised a fresh install, and noticed the user-level rules, which it said it would leave alone.
2. **Asked four questions** (the limit is five): which kit (suggesting developer), where the notes live, client or solo work, and project or user install.
   - The answers: developer, notes later, solo demo, project level.
3. **Showed the plan before writing.** It ran the installer with `--dry-run` and summarised the plan:
   - the files to create;
   - the one file to change (`CLAUDE.md`, inside the markers only), with its backup folder;
   - the third-party skills, which it would not install.

   Then it asked "Shall I run it with `--yes`?"
4. **Installed on a yes**, then ran the doctor and diffed `CLAUDE.md` against the backup itself.

## Checks

| Check | Result |
|---|---|
| At most five questions | 4 |
| Plan shown before any write | yes: the folder held only `.git` and `CLAUDE.md` after the dry-run turn |
| `scripts/doctor.sh --project <dir>` | every line `ok`, no FAIL |
| User's text in `CLAUDE.md` | byte-identical (compared against a copy taken before the session) |
| What a session in the project loads, with a **clean** Claude Code configuration | `ship`, `hostile-review`, `interview`, `answer-review`, `handoff`, `ui-check` and `ticket-gap-analysis` as skills and slash commands, and the last two also as agents |

## Limits of this run

- **The adopting session ran under the tester's own Claude Code configuration**, which has its own user-level rules, skills and plugins. The agent noticed those rules and said it would leave them alone. Some of its behaviour, and the doctor finding every pinned third-party skill, reflect that machine rather than a new user's.
- **The "what loads" check above is the clean one.** It started Claude Code with `CLAUDE_CONFIG_DIR` pointed at an empty folder, so only the project's own `.claude/` could supply those names. That session wasn't logged in, which doesn't matter here: Claude Code lists what it loaded before it needs an account.
- **An earlier version of this check went wrong in a useful way.** Under the tester's configuration, a skill named `address-review` didn't load. The cause was a `skillOverrides` entry in the tester's `~/.claude/settings.json` switching that name off, not Claude Code itself: with a clean configuration it loads. [dev.md](dev.md) now says to check that setting first.

ADOPT.md gained one step from this round: recording where the notes live (step 8), which the review of this branch found missing. Otherwise the agent followed every step in order and stopped where it says to stop.
