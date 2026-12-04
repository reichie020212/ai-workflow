---
description: "Apply code-review feedback to a pull request (a teammate's review, a bot's comments, inline threads, or the review step inside ship) without leaving the pull request more broken than before. Records a failure baseline first, judges each comment before touching code, re-runs the same suites and requires the failing set to be a subset of the baseline, and counts \"done\" only when CI is green. Triggers - \"address the review\", \"address the comments\", \"apply the review feedback\", \"the reviewer said\", \"fix the review findings\", a pasted review or comment link."
---

Follow <root>/core/procedures/address-review.md exactly. Then, if <addon-dir>/address-review.local.md exists, follow it too.

What to apply it to: $ARGUMENTS
