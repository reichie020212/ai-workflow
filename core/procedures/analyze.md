---
name: analyze
description: Analysis mode, understanding before acting. Read and explain without editing anything - trace an error to its root cause, map how existing code works, or compare the current state with a desired one. Every claim cites file:line. Triggers - "analyze", "take a step back", "why does this fail", "how does this work", "what would it take to", /analyze.
kit: developer
needs: []
command: true
---

# Analyze

## When to use

Before changing anything you don't yet understand: an unclear error, unfamiliar code, or a feature request whose size you can't judge. Use it whenever the user says "take a step back".

## Rules

- **No edits.** Read and explain only; recommendations, not changes.
- **Cite evidence.** Every claim names `file:line`. A claim without a location is a guess, and must say so.
- **Root cause, not symptom.** Keep asking why until the answer is a line of code or a decision, not a restatement of the error.

## Steps

Pick the kind of analysis the question calls for.

### Error analysis (given a log or an error)

1. Name the error type and where it was raised.
2. Trace the path that led there, call by call, with `file:line` for each.
3. Separate the root cause from the symptoms.
4. List related code that may share the problem or depend on the fix.

Report: error, location, root cause, call path, related code, recommended fixes (smallest first).

### Code analysis (how does this work?)

1. Find the entry points.
2. Follow the data from input to storage or output.
3. Note dependencies and side effects: what this reads, writes, triggers or relies on.
4. Note the patterns it follows, and anything that looks wrong, with locations.

Report: entry points, data flow, dependencies, patterns, concerns.

### Gap analysis (what would it take?)

1. Describe the current behaviour, with locations.
2. Describe the desired behaviour.
3. List each gap: current, desired, files affected.
4. Estimate the size: files to change, new files, tests to add or update.

Report: current state, desired state, a gap table, the size estimate.

### Then

Give clear recommendations and ask whether to start building, dig further, or write a plan first.

## Local add-on

If `analyze.local.md` exists in the local add-on folder, follow it after these steps.
