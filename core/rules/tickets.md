# Rule: tickets and pull requests

This applies where the project tracks work in tickets (issues). A solo project without them can skip it.

- **Before starting a ticket, look for earlier work on it:** pull requests and branches that mention it (`gh pr list --state all --search "<n> in:title,body"`, or your host's equivalent). Read what they did. A mention is not a fix.
- **Link every pull request to its ticket, both ways.** A closing keyword (`Closes #N`) only when the pull request fully resolves the ticket; otherwise `Refs #N` or `Part of #N`, and a comment on the ticket naming the pull request. The project's own rule wins.
  **Why:** a closing keyword on partial work closes the ticket early, and nobody notices the rest is missing.
- **Check the link landed** after opening (on GitHub: `gh pr view <n> --json closingIssuesReferences`).
- **Merged without the link?** Close the ticket by hand with a comment naming the pull request; editing a merged pull request doesn't close anything.
- **Copy the ticket's labels onto the pull request** where the project asks for it.
- **Project boards are read-only to you** unless the user says otherwise. Report a card that should move; don't move it.
