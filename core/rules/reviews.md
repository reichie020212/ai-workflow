# Rule: reviews

- **Pick the review by whose work it is.** Your own work (your pull request, your branch, your uncommitted changes) gets the hostile-review procedure, where your kit includes it. Someone else's gets a standard review: read the head with `git show <sha>:<path>`, give every finding a failure scenario, label unverified ones "(plausible)".
  **Why:** the hostile review costs several times a standard one. It pays off where you are the last check before merge and least able to see your own mistakes.
- **Find authorship from the pull request** (`gh pr view <n> --json author`, or your host's equivalent), not from memory or the branch name.
  **Why:** branch names are copied, reused and pushed by other people; the pull request's author field isn't.
- **Land a verdict.** On a host with formal reviews, submit approve, request changes, or comment (only when there is no verdict to give, or on your own pull request). Put the verdict on the body's first line too.
  **Why:** a plain comment leaves the pull request looking unreviewed, and an old "changes requested" keeps blocking until a new verdict replaces it.
- **Never review your own work in the context that wrote it.** Use a fresh session or subagent.
  **Why:** the context that wrote the code shares its blind spots.
- **Comment whenever you change a pull request after review:** a fix, a rebase, a force-push, a version bump, a re-run. Say what changed, why, what you re-verified, and whether an approval was dismissed.
  **Why:** a reviewer can't see what moved under their approval unless you tell them.
- **If a standard review finds something systemic** (a security or data-integrity hole, a whole class of the same bug), say so and ask the user whether to escalate. Never escalate on your own.
  **Why:** escalation multiplies the cost and changes the tone toward a colleague's work; that is the user's call.
