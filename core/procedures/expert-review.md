---
name: expert-review
description: Review recent changes from several expert perspectives at once - code quality and security, user experience for UI changes, and verification that the change installs and its tests pass - against the project's own standards documents. Produces one summary ranked by severity. Triggers - "expert review", "review this from every angle", /expert-review.
kit: developer
needs: [subagent]
command: true
---

# Expert review

One reviewer has one lens. Running several narrow reviewers side by side catches what each misses, and a merged summary keeps the result readable.

## When to use

On a set of changes (a branch, a diff, a pull request) when you want breadth across code, UX and verification rather than the depth of a [hostile review](hostile-review.md). It complements a hostile review; it doesn't replace it for your own pull requests.

## Steps

1. **Find the project's standards:** its instructions files, contributing guide, style or principles documents, and decision records. Each reviewer checks against these, not against generic taste.
2. **Run three reviewers in parallel**, each in its own fresh context with the diff and the standards:
   - **Code:** security and access control, the project's naming conventions, framework-version pitfalls the project documents, error handling and logging, and no debug leftovers.
   - **UX** (only when the change touches UI): layout against neighbouring screens, the project's form and page patterns, extension points other code may hook into, states (empty, loading, error), keyboard use and contrast.
   - **Verification:** run the tests for what changed and read the runner's result line. Confirm the change installs or builds cleanly, and look for the anti-patterns the project lists.
3. **Merge the findings** into one summary, each tagged with the reviewer that raised it and its `file:line`:

   ```markdown
   ## Expert review

   ### Must fix
   - **[Code]** file:line: problem → fix

   ### Should fix
   - **[UX]** file:line: problem → recommendation

   ### Suggestions
   - **[Verification]** file:line: idea

   ### Checks
   | Check | Result | Notes |
   |---|---|---|
   | Naming conventions | pass / fail | |
   | Security and access | pass / fail | |
   | Tests | pass / fail | result line quoted |
   | UI patterns | pass / fail / n/a | |
   ```
4. Every "must fix" carries a failure scenario (inputs → wrong result). Anything not verified is labelled `(plausible)`.

## Without subagents

Run the three reviews one after another in this context, as long as this context did not write the changes. If it did, give the user a ready-to-paste prompt for a fresh session instead.

## Local add-on

If `expert-review.local.md` exists in the local add-on folder, follow it after these steps. Project-specific checklists belong there, for example the framework version's known traps.
