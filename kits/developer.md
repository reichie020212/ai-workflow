---
kit: developer
core: [core/brain.md, core/workflow.md, core/rules/facts.md, core/rules/git.md, core/rules/reviews.md, core/rules/tickets.md, core/rules/planning-and-testing.md, core/rules/background-work.md, core/rules/messages.md]
procedures: [ship, hostile-review, answer-review, interview, analyze, expert-review, handoff, ui-check, ticket-gap-analysis, adr-create, adr-sync]
third_party:
  - {name: superpowers, version: "7.0.2", source: "claude-plugins-official", used_by: [ship, interview]}
  - {name: antislop, version: "3.2.21", source: "anti-slop", used_by: [ship, hostile-review, answer-review, interview]}
  - {name: code-review, version: "1.0.1", source: "claude-plugins-official", used_by: [standard review fallback]}
---

# Developer kit

For anyone who changes code with an AI agent. It covers a change from the first question to the merge: sharpen the spec, build it on a branch, review your own work in a fresh context, answer reviewers without breaking anything, and check the base again before merging.

## What it installs

- **The brain and the workflow:** [core/brain.md](../core/brain.md), [core/workflow.md](../core/workflow.md).
- **The shared rules** (in `core/rules/`): [facts](../core/rules/facts.md), [git](../core/rules/git.md), [reviews](../core/rules/reviews.md), [tickets](../core/rules/tickets.md), [planning and testing](../core/rules/planning-and-testing.md), [background work](../core/rules/background-work.md), [messages](../core/rules/messages.md). Each rule keeps its reason.
- **Procedures** (in `core/procedures/`):

  | Procedure | Use it to |
  |---|---|
  | [ship](../core/procedures/ship.md) | take a change from branch to a ready pull request, and later to merge; or, on a project without pull requests, to a local merge you approve |
  | [hostile-review](../core/procedures/hostile-review.md) | review your own work as if it were broken |
  | [answer-review](../core/procedures/answer-review.md) | apply review feedback without regressing anything |
  | [interview](../core/procedures/interview.md) | turn a rough spec into one ready to build |
  | [analyze](../core/procedures/analyze.md) | understand a problem before acting on it |
  | [expert-review](../core/procedures/expert-review.md) | look at a change from several specialist angles |
  | [handoff](../core/procedures/handoff.md) | hand finished work over: push, file the issue, open the linked pull request |
  | [ui-check](../core/procedures/ui-check.md) | check a change in a real browser and report it |
  | [ticket-gap-analysis](../core/procedures/ticket-gap-analysis.md) | see what a ticket and its children still need |
  | [adr-create](../core/procedures/adr-create.md) | record an architecture decision |
  | [adr-sync](../core/procedures/adr-sync.md) | find decision records the code no longer matches |

- **For Claude Code:** a skill per procedure, a slash command where the procedure is one, and subagents for `ui-check` and `ticket-gap-analysis`.

## Third-party skills it uses

Pinned in the front matter above. The installer lists them and never installs them; the doctor warns when one is missing. Each procedure still runs without them, with a step skipped:

- **superpowers:** brainstorming, plan writing, test-driven development and verification habits that `ship` and `interview` lean on. Without it the procedures' own steps still apply.
- **antislop:** a writing-style filter for prose others read. Without it, the claims check in `ship` still runs; only the style pass is skipped.
- **code-review:** the standard review for someone else's pull request. Without it, review by hand with a formal verdict.

## Install

See `ADOPT.md` at the root of the ai-workflow repository. In short: `scripts/install.sh --kit developer --tool <your tool> --project <dir>`, read the plan, then run it again with `--yes`.
