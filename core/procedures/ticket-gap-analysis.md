---
name: ticket-gap-analysis
description: Read a ticket and every ticket linked under it, then check each acceptance criterion against the code as it is now, and report what is done, partial or missing with file and line evidence. Read-only. Use it before starting a ticket, before closing one, or when someone asks whether something is implemented. Triggers - "check ticket N", "is N implemented", "analyze issue N and its children", "gap analysis for N", "what's left on N".
kit: developer
needs: [shell, gh]
command: true
---

# Ticket gap analysis

A ticket's state on the board says what someone last clicked, and a mention in a pull request says someone talked about it. Neither says the code does what the ticket asks. This procedure checks the code itself, criterion by criterion.

## When to use

- Before starting work on a ticket: it may be done already, or half done under another pull request.
- Before closing a ticket, or when someone asks "is this implemented?".
- When a parent ticket has children and you need to know which are really finished.

It reads and reports. It never edits code, runs tests that change data, comments on tickets or closes them. Those are separate actions the user decides on after reading the report.

## Steps

### 1. Pin the repo and the ticket

Accept a number, `#N` or a full URL, and turn it into the issue number. Find the repo from the working directory unless the user named one:

```bash
gh repo view --json nameWithOwner -q .nameWithOwner
```

If `gh` isn't signed in, or the folder isn't a GitHub repo, stop and say so. Don't guess.

Check the code is current: `git fetch` and read the default branch with `git show origin/<branch>:<path>`, not a working tree that may be a stale feature branch.

### 2. Collect the ticket set

```bash
gh issue view <N> --json number,title,body,state,labels,url,comments
```

Find the children in the body and in the comments from the ticket's author:

- sections named like Scope, Sub-issues, Children or Linked tickets;
- task-list lines (`- [ ] #401`, `- [x] https://github.com/<owner>/<repo>/issues/402`);
- issue URLs, and `#N` references in a list or link (ignore ones that are clearly a version, a hash or a pull request).

Fetch each child the same way and look for its children. Limits: **3 levels deep and 20 tickets in all**, with no ticket fetched twice. If you hit a limit, say so in the report. A link to another repo is listed as out of scope, not fetched, unless the user asked.

Also look for pull requests that already address each ticket, and read what they did:

```bash
gh pr list --state all --search "<N> in:title,body"
```

A mention is not a fix. Follow-up tickets are often filed by citing the very pull request that deferred them.

### 3. Check each criterion against the code

For every ticket, list its acceptance criteria (or, without a list, the concrete behaviours the body asks for). For each one:

1. Pick out what to search for: module or package names, model or class names, fields, functions, routes, labels and button text quoted in the ticket.
2. Search the repo, then open each hit to confirm it is the real implementation, not a test fixture, a stub or a string in a comment.
3. Cite `path:line` for every claim, so the reader can jump straight to it.
4. Grade it:
   - **Done:** the behaviour exists and is wired end to end;
   - **Partial:** something exists but isn't finished: a model with no logic, a view with no fields, a button with no handler, or only some of the cases;
   - **Missing:** nothing implements it;
   - **Can't tell:** the criterion is too vague to check. Say what you would need to know.

### 4. Write the report

```markdown
# Gap analysis: #<N> <title>

**Repo:** <owner/repo> at <branch> <short sha>
**Tickets read:** <list, with state>; limits hit: <none | which>
**Related pull requests:** <list, with what each delivered>

## #<N> <title> (<open|closed>)
| Criterion | Status | Evidence |
|---|---|---|
| ... | Done / Partial / Missing / Can't tell | `path:line`, or what was searched |

(one section per ticket)

## Summary
- Done: ... Partial: ... Missing: ... Can't tell: ...
- Suggested next step per ticket: close with evidence / finish / start / ask the author
```

Report every criterion, even when the list is long. A "Missing" with the searches you ran is more useful than a guess at "probably done".

## Local add-on

If `ticket-gap-analysis.local.md` exists in the local add-on folder, follow it after these steps.
