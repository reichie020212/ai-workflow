# Rule: tickets and pull requests

This applies where the project tracks work in tickets (issues). A solo project without them can skip it.

- **Before starting a ticket, look for earlier work on it:** pull requests and branches that mention it (`gh pr list --state all --search "<n> in:title,body"`, or your host's equivalent). Read what they did. A mention is not a fix.
  **Why:** tickets get worked twice when the first attempt is half-merged or abandoned under a different title.
- **Link every pull request to its ticket, both ways.** A closing keyword (`Closes #N`) only when the pull request fully resolves the ticket; otherwise `Refs #N` or `Part of #N`, and a comment on the ticket naming the pull request. The project's own rule wins.
  **Why:** a closing keyword on partial work closes the ticket early, and nobody notices the rest is missing; `Refs` alone doesn't show on the ticket on every host.
- **Check the link landed** after opening (on GitHub: `gh pr view <n> --json closingIssuesReferences`).
  **Why:** a keyword in the wrong place, or a pull request to a non-default branch, silently doesn't link.
- **Merged without the link?** Close the ticket by hand with a comment naming the pull request; editing a merged pull request doesn't close anything.
  **Why:** the ticket otherwise stays open for work that has shipped.
- **Copy the ticket's labels onto the pull request** where the project asks for it.
  **Why:** boards and release notes are often built from labels.
- **Project boards are read-only to you** unless the user says otherwise. Report a card that should move; don't move it.
  **Why:** a board is how other people plan; a card moved by an agent changes their plan without anyone deciding to.
