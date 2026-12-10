# The brain: notes the agent reads first and updates after

An agent starts every session knowing nothing about your project beyond what its files say. The brain is a small set of plain Markdown notes holding what the code and the trackers don't: why decisions were made, what is still open, who to ask. The agent reads them before working and updates them when a task finishes.

Any notes app works (Obsidian, a folder of Markdown files, a wiki), as long as the agent can read and write plain text there.

## Where the notes are

The instructions file (`CLAUDE.md`, `AGENTS.md`, `GEMINI.md`) holds a line starting `Project notes:` with their path or link. If it has none, ask the user once and add that line outside the ai-workflow block.

## The notes

**Per project**, one folder with five notes:

| Note | Holds |
|---|---|
| **Overview** (`<Project>.md`) | what the project is, its current state in a few dated lines, and links to the rest |
| **Decisions** | one row per decision: date, decision, who decided, why, where it applies |
| **Waiting on** | open questions and tasks only, one or two lines each, with who, since when, and a link |
| **People and channels** | who does what, how to reach them, which channel is for what |
| **Log** | answers, test results and events, newest first, each dated with its source |

**Per client**, one shared note holds what all of that client's projects share: working rules, people and their accounts, chat channels with their IDs, environments, repos and the current release. Write a shared fact there once, not in every project. A personal project needs only a single note, with the same sections in one file (template: `profiles/template/personal-note.md` in the ai-workflow repository): how you work there (base branch, whether changes end in a pull request or a local merge, commit rules, the run and test commands), status, decisions, open items and a log. The rules below apply to it section by section.

## When to read

- **Before starting work on a project:** read the overview, `Waiting on` and `Decisions`. Search the `Log` for what you need rather than reading it whole.
- **Notes are leads, not evidence.** Before a fact from the notes goes into anything other people read (a comment, a message, a document), check it at its source: the code, the ticket, the original message.
  **Why:** a note records what was true when it was written. Copying it forward unchecked turns a stale fact into a published one.

## When to write

- **When a task finishes**, as its last step before reporting back. A task has finished when something worth recording happened and is settled: a deliverable handed over, a change opened or merged, a decision made, an answer received, a new open item.
- **One update per task**, not one per message.
  **Why:** a session can end at any time with no warning, so notes held back for "later" are lost.

## What to write, and where

| It is | Goes to |
|---|---|
| A decision (who decided what, and why) | a row in `Decisions` |
| An answer, a test result, an event, a date that moved | a line in `Log`, newest first |
| A new question or task for someone | an item in `Waiting on` |
| An open item that is now answered | delete it from `Waiting on`; record the answer in `Decisions` or `Log` |
| A fact all of a client's projects share | the client note |

- **Do write** decisions and their reasons, who does what, working rules, links to tickets and documents, open questions, and facts that last (where things are, what a system does). Date each entry and name its source.
- **Don't write** state a tracker already holds (ticket status, merge state, counts, a document's current wording); link to the tracker instead.
  **Why:** copied state goes stale silently, and the next reader trusts it.
- **Never write** secrets, credentials or anyone's personal data.

## Keeping "Waiting on" honest

Open items only. When one is answered, record the answer and delete the item. Now and then, check each item against its ticket or thread: anything closed or merged since the item was written is probably answered.
