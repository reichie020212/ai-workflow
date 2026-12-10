# The workflow on one page

1. **Read the brain** before you start: see [brain.md](brain.md).
2. **Understand before you build.** For anything touching more than a couple of files, research first, then write a plan, then implement. A rough spec gets sharpened by an interview: [procedures/interview.md](procedures/interview.md).
3. **Ship in small, reviewable steps:** a feature branch, frequent commits, tests, a draft pull request, a hostile review of your own work in a fresh context, then ready. On a project without pull requests (often a personal one), the same steps end in a local merge you approve. See [procedures/ship.md](procedures/ship.md).
4. **Review by whose work it is.** Your own work gets a hostile review: [procedures/hostile-review.md](procedures/hostile-review.md). Someone else's gets a standard review with a formal verdict.
5. **Answer review feedback without making things worse:** [procedures/answer-review.md](procedures/answer-review.md).
6. **Check every fact at its source** before it goes to anyone else.
7. **Update the brain** when the task finishes.

The shared rules, each with its reason, are in `core/rules/`:

- [facts](rules/facts.md): check every fact at its source before it goes out;
- [git](rules/git.md): branches, commits, hooks, history;
- [reviews](rules/reviews.md): which review for whose work, and always a verdict;
- [tickets](rules/tickets.md): linking work to tickets, for projects that use them;
- [planning and testing](rules/planning-and-testing.md): plan first, test first, and what counts as a pass;
- [background work](rules/background-work.md): how to wait on long runs without fooling yourself;
- [messages](rules/messages.md): anything sent in the user's name.
