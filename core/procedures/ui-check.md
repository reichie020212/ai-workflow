---
name: ui-check
description: Check a change in a real browser and write down what happened, scenario by scenario, with evidence. Use it when a change reaches something a person sees or clicks (a page, a form, a button, a report), when the user asks for a browser test or an end-to-end check, or as the UI step inside ship. Needs a browser tool; without one, skip the step and say so. Triggers - "check it in the browser", "browser test", "end-to-end check", "test the UI", "write up a test report", the UI step of ship.
kit: developer
needs: [browser]
command: true
---

# UI check

Unit tests set fields directly and call methods with the right arguments. A person can't: they see only what the page shows, and they fill in only what it lets them reach. A whole class of bug lives in that gap (a value the page shows but never sends back, a button that needs a field the page hides until after the click, a list that errors for one role), and only a real browser finds it.

## When to use

- The change touches something a person sees or uses: a page, form, list, dialog, button, menu, report or email.
- The user asks for a browser test, an end-to-end check or a test report.
- The UI step of [ship](ship.md), when the diff reaches the interface.

Don't run it for changes with no visible surface, and don't start a browser on your own for a generic "test this": ask whether a browser check is wanted.

**No browser tool?** Skip this procedure, tell the user the UI was not checked and why, and list the scenarios you would have run so a person can run them by hand. Never report a UI as checked when it wasn't.

## Steps

### 1. Plan the scenarios from the diff

Read the change and write the scenarios before opening the browser:

- the main path the change exists for;
- each state, role or permission level the change treats differently;
- the edge the change is most likely to get wrong: an empty list, a long value, a required field left blank, a save followed by a reload.

For each one note the preconditions, the steps and what you expect to see.

### 2. Get the environment

You need the URL, a login for each role in the plan, and the build or branch running there. Ask for anything you don't have. **Never guess credentials.**

If the running app doesn't have the change yet (it needs a restart, a rebuild or a data upgrade), do that first, or stop and say so. A check against old code proves nothing.

### 3. Run each scenario

For every scenario:

1. Navigate, then take a snapshot of the page before acting on it.
2. Act the way a person would: click what they would click, type into the field they would see. Don't set values through scripts or the address bar unless that is the scenario.
3. Check the result against what you expected: the visible text, the saved value **after a reload**, and the next screen.
4. Read the browser console and the failed network requests. A script error, a 4xx or 5xx response, or a server traceback is a failure even when the page looks fine.
5. Take a screenshot when it adds evidence, with a name that says what it shows.

If a scenario fails, capture the evidence (screenshot, console excerpt, the failing request) before moving on. Skip scenarios that depend on the failed one and mark them skipped, with the reason; keep running the independent ones.

**Assume the app holds real data.** Prefer reading and opening over creating, changing or deleting, unless the user asked for it or the environment is yours to throw away. Don't capture passwords, tokens, session cookies or personal data in screenshots or logs.

### 4. Write the report

```markdown
# UI check: <change>

**Date:** <date>
**Environment:** <URL, user(s), branch or commit>
**Scope:** <what was checked>

## Summary
- Scenarios: N (passed X, failed Y, skipped Z)
- Overall: PASS / FAIL / PARTIAL

## Scenarios
### 1. <name>: PASS / FAIL / SKIPPED
**Preconditions:** ...
**Steps:** 1. ... 2. ...
**Expected:** ...
**Actual:** ...
**Evidence:** screenshots, console lines, requests

## Issues found
- **[severity]** <title>: what happened, how to reproduce, evidence
```

When the user asks for test *documentation* rather than a report, keep the same shape but write the steps so a person can replay them without you.

Before you hand it over, check that:

- every scenario listed was actually run in the browser;
- each one has an Expected and an Actual;
- the summary counts match the scenario list;
- failures read as failures and partial results as partial.

### 5. Report, don't fix

This procedure tests. If it finds a bug, the report says so and the fix goes through the normal change process. Inside [ship](ship.md), a failure goes back to the implementation step.

## Local add-on

If `ui-check.local.md` exists in the local add-on folder, follow it after these steps.
