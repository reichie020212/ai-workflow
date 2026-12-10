# Adopting ai-workflow (instructions for an AI agent)

You are an AI agent. Your user asked you to set this workflow up. Follow these steps in order. Ask before you change anything, keep your messages to the user short, and stop and ask whenever a step doesn't fit what you find.

## Rules for the whole setup

- **Never change anything without an explicit yes** to a plan you showed.
- **Never touch the user's own content.** The installer writes its rules between `<!-- ai-workflow:begin -->` and `<!-- ai-workflow:end -->` markers and leaves everything else in the file byte for byte. If you edit by hand, do the same.
- **Back up first.** The installer copies every file it will change to `.ai-workflow-backup/<timestamp>/`.
- **Never install third-party plugins or skills on your own.** List the ones the kit uses and let the user decide.
- **Never copy secrets or personal data** into any file.

## 1. Get the repo

If the user gave a URL, clone it to a stable place they agree to (suggest `~/.ai-workflow`). If it is already cloned there, run `git -C <clone> pull`. From here on, `<clone>` is that path.

If `.ai-workflow/installed.lock` already exists in the project, this is an update: follow [UPDATE.md](UPDATE.md) instead.

## 2. Work out where you are

- **Your tool:**

  | Tool | `--tool` value |
  |---|---|
  | Claude Code | `claude-code` |
  | Codex | `codex` |
  | Gemini CLI | `gemini` |
  | anything else, or no shell access | `copy` |

  `copy` puts the full text of the kit (about 95 KB for the developer kit) into one instructions file, which the tool then loads in every session. Prefer a tool-specific mode when one fits.

- **The project:** the current working directory, or its git root.
- **What already exists there:**
  - `CLAUDE.md`, `AGENTS.md`, `GEMINI.md`;
  - `.claude/skills`, `.claude/commands`, `.claude/agents`;
  - any rules the user keeps at user level (`~/.claude/CLAUDE.md`, `~/.codex/AGENTS.md`…).

Tell the user in two or three lines what you found.

## 3. Ask at most five questions

Ask only what you couldn't work out yourself, one at a time:

1. **Role** decides the kit: writes or reviews code → `developer`; runs several agent sessions and approves what they send → `manager`; infrastructure → `devops`; anything else (PM, QA, design) → `minimal`. Read `<clone>/kits/<kit>.md` for what each contains, and say if a kit is still marked in progress.
2. **AI tool**, if step 2 left it unclear.
3. **Notes app**: where the brain will live (Obsidian, plain Markdown in a folder, a wiki…). See [core/brain.md](core/brain.md).
4. **Team chat**: only for the manager kit.
5. **Client work, team, or personal project?** Client work gets a client note and five project notes from `profiles/template/`; a team project without a client gets the five project notes; a personal project gets the single [personal note](profiles/template/personal-note.md). For a personal or solo project, also ask whether changes end in a pull request or a local merge they approve: [ship](core/procedures/ship.md) has a local mode for the second, and the answer goes in the notes.

## 4. Choose where it installs

- **The project (default):** the kit's files are copied into `.ai-workflow/` in the project, so teammates get the same workflow through git.
- **User level:** the files stay in `<clone>` and every project the user opens gets them. Choose this only if the user asks.

## 5. Show the plan

Run, with the values from steps 2–4:

```bash
<clone>/scripts/install.sh --kit <kit> --tool <tool> --target <project|user> --project "<project dir>" --dry-run
```

Show the user the output: each file it would write, each existing file it would change, and where the backup goes. Point out anything that touches a file the user already had.

**Without shell access:** read `<clone>/kits/<kit>.md`, then show the user the files you would copy and the single block you would add to their instructions file.

## 6. Install, only on a yes

Run the same command with `--yes` instead of `--dry-run`. Without shell access, write the block by hand, between the markers.

## 7. Check it

Run `<clone>/scripts/doctor.sh --project "<project dir>"` (or `--user`). Report each line that isn't `ok`, with what it means:

- a **missing third-party skill** means the steps that use it are skipped. Tell the user which ones, and how to install it if they want.
- a **FAIL** means the install is incomplete. Fix it or roll back from the backup.

## 8. Set up the brain and local add-ons

- **The brain:** offer to create the notes described in [core/brain.md](core/brain.md) in the user's notes app, from `profiles/template/` (the personal note for a personal project). Fill in what you already know from the project: base branch, how changes end, the run, test and lint commands. Then record where they are: add a line `Project notes: <path or link>` to the instructions file, **outside** the marked block (the installer rewrites everything inside it). Later sessions find the notes through that line.
- **Local add-ons:** explain them in one line. Steps that belong only to this user or this project (a report to a manager session, a test-database clean-up, a commit email) go in `<procedure>.local.md`:
  - in `.ai-workflow.local/` (project install);
  - or in `~/.config/ai-workflow/local/` (user install).

  Each procedure follows its add-on after its own steps.
- **Git:** offer to add `.ai-workflow-backup/` to the project's `.gitignore`, and `.ai-workflow.local/` too when the add-ons are personal rather than shared with the team.

## 9. Finish

Tell the user, in a few lines:
- what was installed and where;
- how to use it (for Claude Code: `/ship`, `/hostile-review`, `/interview`, `/answer-review`);
- that "update my workflow from <repo>" runs [UPDATE.md](UPDATE.md);
- how to remove it: delete the marked block and `.ai-workflow/`, or restore the backup.
