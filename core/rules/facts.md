# Rule: check every fact at its source

Before anything that states a fact leaves the machine (a reply, a commit message, a pull request body, an issue, a review, a document, a message to anyone), check each fact at its source in this session. If you can't, mark it "(unverified)" or leave it out.

**Why:** a wrong sentence reads exactly like a right one, and once someone else has read it, correcting it costs more than checking it would have.

| The fact is about | Its source |
|---|---|
| What code does, a field, a default, a limit | the code at the right revision (`git show <ref>:<path>`), never memory or the working tree of another branch |
| What a ticket, pull request or thread says | the ticket, pull request or thread, read now |
| Moving state: merged, approved, CI, versions, dates | re-read just before sending |
| Who someone is, how to reach them | your notes' people list and the live thread, never memory |
| "X doesn't exist", "nothing calls this", "no document covers it" | a fresh search, every time |
| An event you only heard about | the message or log itself; if only your notes have it, say it is second-hand |

- **Notes are leads, not evidence.** A note says what was true when it was written. Check it before it goes into anything another person reads.
  **Why:** copying a stale note forward turns it into a published mistake.
- **Re-derive the premise of a question** before you ask the user to decide something.
  **Why:** a question built on a wrong premise wastes their decision, and they may not spot the premise.
- **When you find a mistake you published, correct it where it was published,** and search for the same sentence elsewhere.
  **Why:** the same sentence usually lives in more than one place, and the copy you didn't fix keeps the mistake alive.
