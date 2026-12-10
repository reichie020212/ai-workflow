# ai-workflow

> **AI agents:** to set this workflow up in your current project, follow [ADOPT.md](ADOPT.md) step by step. Ask before changing anything.

A way of working with AI coding agents, written down so any agent can follow it.

It is built from a few weeks of daily use on a real team project and four days of deliberate testing. It works with Claude Code, Codex, Gemini or any model that can read files. The developer kit is complete; kits for managers, DevOps and roles that don't write code are outlined and in progress.

## Set it up

Open your AI agent in the project where you want it and say:

> Set up my AI workflow from https://github.com/reichie020212/ai-workflow. Follow its ADOPT.md.

The agent:
1. looks at what you already have;
2. asks you at most five questions;
3. shows you exactly what it would add or change;
4. installs only when you say yes, after backing up anything it touches.

Later, say "Update my workflow from https://github.com/reichie020212/ai-workflow" and it follows [UPDATE.md](UPDATE.md).

### On a personal project

Same sentence, in the project's folder. When the agent asks, say it's a **personal project**, and whether you want each change to end in a **pull request** or a **local merge you approve**. You get:

- one note for the brain instead of five (`profiles/template/personal-note.md`), holding how you work there, status, decisions, open items and a log;
- `ship`, `hostile-review` and `answer-review` in local mode if you merge locally: a branch, tests, a review in a fresh context, then a merge only on your yes;
- the same rules as on a team project. The ticket rule simply doesn't apply if you don't use tickets.

## What's in it

| Layer | What it is |
|---|---|
| **Brain** ([core/brain.md](core/brain.md)) | Notes the agent reads before working and updates after each task, so context survives between sessions. Any notes app works; a personal project needs one note. |
| **Rules** (`core/rules/`) | Short standing rules, each with its reason: check facts at their source, git, reviews, tickets, planning and testing, waiting on background work, and anything sent in your name. |
| **Procedures** (`core/procedures/`) | Step-by-step ways of doing recurring work: shipping a change, reviewing your own work hostilely, addressing review feedback, interviewing you to firm up a spec, and more. Each is written once. |
| **Kits** (`kits/`) | Which brain, rules and procedures each role gets. |
| **Adapters** (`adapters/`) | Thin, generated wrappers that let a specific tool (Claude Code skills and slash commands, Codex, Gemini) run the procedures. |
| **Profiles** (`profiles/template/`) | Where *your* specifics go: people, channels, repos, environments. They stay in your own notes, never in this repo. |

## Kits

| Kit | For | State |
|---|---|---|
| developer | anyone who writes and reviews code, on a team or on a personal project | usable |
| minimal | anyone, including PM and QA | in progress (the rules are in) |
| manager | someone who runs several agent sessions and approves what they send | in progress (the rules are in) |
| devops | infrastructure work | in progress (the rules are in) |

## Principles

- **Check facts at their source** before anything goes to other people.
- **Plan before building**, and test first.
- **Works with or without a team:** the same steps end in a pull request, or in a local merge you approve on a personal project.
- **Review your own work as if it were broken**, in a fresh context that didn't write it.
- **Nothing is sent in your name without your approval** of the exact text.
- **Each procedure lives in one place**; tool wrappers only point at it.

## Licence

MIT. See [LICENSE](LICENSE).
