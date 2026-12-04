---
name: handoff
description: Finish a feature branch with the full handoff in one go - push the branch, file a tracking issue written from a product manager's point of view (as if the work weren't done yet), open the pull request in the developer's voice, and link them so merging closes the issue. Triggers - "push and file an issue and a PR", "make a ticket as if a PM wrote it and attach the PR", "push, issue, PR, link them".
kit: developer
needs: [shell, gh]
command: false
---

# Handoff: push, issue, pull request, link

## When to use

When a branch is ready (commits exist, tests pass, it has been reviewed) and the user wants three things on the code host at once: the pushed branch, a tracking issue, and a pull request linked to it.

**Why the issue is written as a fresh request:** the issue should hold the *problem* and the pull request the *solution*. Written from a product manager's side, the issue stays useful as product context for auditors, maintainers and reviewers, instead of repeating the pull request.

If the branch isn't ready (failing tests, uncommitted work), stop and finish it first; this procedure only does the handoff.

## Steps

### 1. Pre-flight

Read the current branch, the remotes, `git status --short`, and `git log --oneline <base>..HEAD`, where `<base>` is the repo's base branch (check the last merged pull request's base if unsure).

**Stop and ask** if:
- HEAD is on the base branch. Offer to create a feature branch.
- There are uncommitted changes that look related. Offer to commit them. Point out unrelated scratch files rather than committing them.
- The branch has no commits ahead of base.

Keep the commit subjects; the pull request summary needs them.

### 2. Push

`git push -u origin <branch>`. Never force-push without the user's explicit yes.

### 3. File the issue, from the product side

Write it **as if nothing has been built**: a product manager filing a request from observed pain.

- **Do:**
  - open with who is affected, what they can't do, and why it matters;
  - state the goal in one sentence;
  - write acceptance criteria as observable behaviour, grouped by area;
  - list deliberately deferred work under **Out of scope**;
  - add optional, non-binding **Notes for the developer**: constraints, prior decisions to honour.
- **Don't:**
  - name files, functions, migrations or commit SHAs;
  - say "I implemented" or "the branch adds";
  - quote test counts or implementation details;
  - paste the pull request summary.

```markdown
## Background
<Who is affected, what's missing or broken, why it matters.>

## Goal
<The desired end state, one short paragraph.>

## Acceptance criteria
### <Area>
- <Observable behaviour>

## Out of scope
- <Deferred sibling work>

## Notes for the developer
- <Constraint or prior decision to honour>
```

Title it like a request ("Families affected by a disaster should be exempt from attendance rules for that period"), not like a commit subject. Create it with `gh issue create --title "<title>" --body-file <file>` and keep the issue number.

### 4. Open the pull request, in the developer's voice

```markdown
Closes #<issue>

## Summary
- <One bullet per major change>
- <Tests: which suites ran, with their result lines>

## Design highlights
- **<Decision>**: <why>

## Out of scope (deliberately)
- <Same list as the issue>

## Test plan
- [x] <Suite that ran and passed, with counts>
- [ ] Reviewer smoke test: <the shortest click-through that shows the headline behaviour>
```

Use `Refs #<issue>` instead of `Closes` when the pull request delivers only part of the issue, or when the project's rules say someone else closes issues; say why. Title the pull request in the repo's commit style. Create it with `gh pr create --base <base> --title "<title>" --body-file <file>`.

### 5. Confirm and report

Check the link landed: `gh pr view <pr> --json closingIssuesReferences`. Report the issue and pull request links, and whether merging will close the issue.

**Repo conventions win.** Follow the project's own style for commit messages, titles, sign-off and signing. Check the last few merged pull requests and the instructions files. The user's own rules (signing, no attribution trailers) win over both.

## Local add-on

If `handoff.local.md` exists in the local add-on folder, follow it after these steps.
