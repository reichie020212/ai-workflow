---
name: ticket-gap-analysis
description: "Read a ticket and every ticket linked under it, then check each acceptance criterion against the code as it is now, and report what is done, partial or missing with file and line evidence. Read-only. Use it before starting a ticket, before closing one, or when someone asks whether something is implemented. Triggers - \"check ticket N\", \"is N implemented\", \"analyze issue N and its children\", \"gap analysis for N\", \"what's left on N\"."
tools: Bash, Read, Grep, Glob
---

Follow <root>/core/procedures/ticket-gap-analysis.md exactly. Then, if <addon-dir>/ticket-gap-analysis.local.md exists, follow it too.
