---
name: adr-create
description: Write an architecture decision record (ADR) for a decision that changes how the system is built and that someone will later ask "why is it like this?" about. Numbered files, each with Context, Decision and Consequences. Triggers - "write an ADR", "record this decision", "document why we chose X", a design choice the team settled after weighing options.
kit: developer
needs: [shell]
command: true
---

# Create an ADR

Code shows what was built. It doesn't show what else was considered, or why that lost. An ADR keeps that reasoning next to the code, so the next person doesn't undo a decision without knowing why it was made, or re-argue it from scratch.

## When to use

Write one when a decision:

- shapes more than one module or component, or a public interface;
- picks between real alternatives, so that someone could reasonably have chosen otherwise;
- would be expensive to reverse: a data model, a dependency, a protocol, a security boundary.

Don't write one for a routine change, a bug fix or something the code already says plainly. A decision log entry or a pull request description is enough there.

## Steps

### 1. Find the ADR folder and the next number

Look for an existing folder (`docs/decisions/`, `docs/adr/`, `adr/`) and follow its naming. If there is none, propose `docs/decisions/` and ask before creating it.

The next number is one more than the highest existing one, zero-padded to the existing width (`ADR-0007-short-title.md`). Numbers are never reused, not even for a deleted or rejected ADR.

### 2. Gather the inputs

You need the problem, the options that were weighed, the choice and who made it. Take them from the conversation, the design doc, the ticket or the pull request. If the choice or its reasons aren't clear, ask: an ADR that invents its rationale is worse than none.

### 3. Write it

```markdown
# ADR-<NNNN>: <decision, as a short statement>

- **Status:** Proposed | Accepted | Superseded by ADR-<NNNN> | Deprecated
- **Date:** <YYYY-MM-DD>
- **Deciders:** <who>

## Context
The problem and the forces at play: constraints, requirements, what made this a decision at all. Facts, not the answer.

## Options considered
1. **<option>**: what it is, what it gives, what it costs.
2. ...

## Decision
What was chosen, in one or two sentences, then why it beat the others.

## Consequences
What becomes easier, what becomes harder, what is now off the table, and what must stay true for this decision to hold (the signal that it should be revisited).

## References
Tickets, pull requests, design docs, code paths.
```

Write it so a newcomer can follow it in a few minutes. Name the code it governs by path, so `adr-sync` can check it later.

### 4. Link it

- If it replaces an earlier ADR, set the old one's status to `Superseded by ADR-<NNNN>` and leave the rest of it as it was. History is the point.
- Add it to the folder's index if there is one.
- Mention it in the pull request that implements the decision.

## Local add-on

If `adr-create.local.md` exists in the local add-on folder, follow it after these steps.
