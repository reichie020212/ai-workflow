---
name: adr-sync
description: Check the existing architecture decision records against the code as it is now, and flag the ones that no longer match. The code is the source of truth; an ADR describes it and doesn't prescribe it. Use it before a release, when onboarding someone, or when an ADR is cited in a review. Triggers - "are the ADRs up to date", "check the ADRs", "audit the decision records", "sync the ADRs".
kit: developer
needs: [shell]
command: true
---

# Sync ADRs with the code

An ADR is written once and read for years. The code moves on in the meantime, and nothing fails when the two drift apart. A stale ADR is worse than a missing one: people trust it, and either "fix" correct code to match it, or reject a change for breaking a decision that has quietly been reversed.

## When to use

- Before a release, or when the ADRs will be read by someone new.
- When a review cites an ADR as a reason, and you aren't sure it still holds.
- After a large refactor of an area that ADRs govern.

## The rule

**The code is the source of truth.** This procedure reports where an ADR and the code disagree. It doesn't decide the code is wrong. If the code should go back to what the ADR says, that is a new change through the normal process, and a person decides it.

## Steps

### 1. List the ADRs

Read every ADR in the folder with its number, title, status and date. Skip `Superseded` and `Deprecated` ones, except to check that what supersedes them exists.

### 2. Check each Accepted ADR against the code

Read the code as it is on the main branch (`git fetch`, then `git show origin/<branch>:<path>`), not a working tree that may be stale.

For each ADR:

1. Pull out the claims it makes that the code could contradict: "we use X for Y", "all Z go through W", "A never calls B", a named dependency, a file layout, an interface.
2. Check each one: find the code it governs, and search for counterexamples, not just one example that agrees.
3. Grade the ADR:
   - **Current:** every claim still holds;
   - **Drifted:** the decision stands but details changed (a renamed module, a moved file, an extra case);
   - **Contradicted:** the code now does something the decision ruled out;
   - **Orphaned:** the code it governs is gone;
   - **Can't tell:** a claim too vague to check.

Use `git log` on the governed paths to find when and why the code moved. The commit or pull request that changed it often explains whether the decision was reversed on purpose.

### 3. Report

```markdown
# ADR sync: <repo> at <branch> <short sha>

| ADR | Status in file | Result | Evidence | Suggested action |
|---|---|---|---|---|
| ADR-0003 <title> | Accepted | Contradicted | `path:line` does X; changed in <commit or PR> | Supersede with a new ADR / update the ADR / raise the code question |
```

For each finding, propose one action:

- **Drifted:** update the ADR's details and add a dated note saying what changed;
- **Contradicted or Orphaned:** write a new ADR that supersedes it (with `adr-create`), or, if the drift looks accidental, raise it as a question for the people who own the decision;
- **Can't tell:** suggest the wording that would make the claim checkable.

Report every ADR, including the current ones: the list of what still holds is what lets a reader trust the rest.

### 4. Apply only what the user approves

Edits to ADRs, and new superseding ADRs, happen after the user picks them from the report. Never rewrite an ADR's Context or Decision to match the code silently: add a dated note or supersede it, so the history stays readable.

## Local add-on

If `adr-sync.local.md` exists in the local add-on folder, follow it after these steps.
