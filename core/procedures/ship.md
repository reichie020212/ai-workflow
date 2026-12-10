---
name: ship
description: Take an approved plan, or any change that touches several files, from the first commit to a pull request that is ready for people to review, and then through teammate reviews to merge. Feature branch off the right base, commits as you go, one full test run, a draft pull request, a browser check when the change reaches the UI, hostile reviews in a fresh context until a round has nothing blocking (at most 3), then ready. Triggers - "ship this", "branch and PR this", "start executing the plan", "begin implementing", "is it ready to merge", "I'm about to merge".
kit: developer
needs: [subagent, shell, gh]
command: true
---

# Ship a change

This procedure runs the delivery of a change from end to end. It does not reimplement review, review answering or browser checks: it calls [hostile-review](hostile-review.md), [answer-review](answer-review.md) and [ui-check](ui-check.md), and it defers to the project's own git rules and test commands.

## When to use

Inside a git repository, when you are about to carry out an approved plan, or start a change that will create or edit several files (a feature, a refactor, a migration). Say that you are using it.

Skip it, without comment, when you aren't in a repository, the change is trivial (one file, a typo, a one-line fix), or the user is only asking a question.

## How it runs

**No "shall I?" checkpoints.** Go through the steps without asking permission between them. Stop only for the questions below that genuinely need the user (an unclear base branch, whether reviews should be posted), and for failures you can't resolve. The run ends with the pull request out of draft; the user may be away the whole time.

**A task's stated constraints override this procedure's defaults.** If the prompt, spec or ticket names a base branch, says not to mark the pull request ready, limits what to run, or routes questions somewhere other than the screen, follow it.

Keep a task list mirroring the steps, and keep it current.

**Two modes.** By default ship ends at a pull request on the project's host. When the repository has no remote, or your notes for this project say the user merges locally without pull requests (common on a personal project), run [local mode](#local-mode-no-pull-request) instead: the same branch, tests and fresh-context review, ending in a local merge the user approves. When it isn't clear which applies, ask once and record the answer in your notes. A missing host command-line tool is not a reason for local mode: use the host's web interface for those steps.

**Host commands.** The commands below use the GitHub CLI (`gh`). On GitLab: `glab mr create --draft --target-branch <base>` for the draft, `glab mr view` for its state, `glab ci status --wait` to wait on CI and `glab mr update --ready` to mark it ready; the other `gh` calls map to the matching `glab` or web-interface step. On any other host, use its web interface or command-line tool for the same step, and say which one you used.

## Claims check: the accuracy gate on everything you publish

Published prose fails by being **wrong**, not by being badly written. A commit message, pull request body, code comment or review reply that states a behaviour you never verified reads exactly like one you did, and no test, linter or CI job checks it. Run this on every piece of prose before it leaves the machine:

1. **List the claims:** every sentence that asserts a behaviour, a guarantee, a default, a number or an absence. Watch for *cannot, always, never, only, unchanged, default, regardless, no X, nothing calls*, and every count, version, timing and limit.
2. **Back each one, or cut it down.** Cite what verified it (a command and its output, a `file:line` at the pull request's head, the test that pins it), or weaken it to what you did verify, or label it unverified and say what would verify it.
3. **Read the source, not memory.** A claim about another repository, a deployed setting or a third-party product's defaults needs the source itself, or an "unverified" label. "I couldn't read it" is a valid sentence.
4. **Search for its twins.** When you correct a claim, `git grep` its wording across comments, docs and the pull request body. The same sentence usually lives in more than one place.

A style check passes a well-written false sentence. This one doesn't, and doing it before review saves a review round.

If the user has a writing-style skill, it may run on prose others will read, after the claims check and never instead of it. It changes wording only, never findings, counts or caveats, and never a comment this change didn't write.

## Steps

### 0. Confirm the repository and find the base branch

1. `git rev-parse --is-inside-work-tree`. If this isn't a repository, stop.
2. Find the **base branch**, the one the pull request will target. Never assume a name. In order:
   - **the task says** (a spec, ticket or prompt naming the target branch);
   - **your notes say:** a base branch remembered for this repository. Check it still exists: `git ls-remote --heads origin <branch>`;
   - **the repository's default branch**, read from the remote: `gh repo view --json defaultBranchRef --jq .defaultBranchRef.name`, or `git symbolic-ref --short refs/remotes/origin/HEAD`;
   - **ask** when the default is doubtful for this work, for example when other work targets a release or integration branch. Offer the candidates.

   Remember a non-default answer in your notes for this repository, so you don't ask again.

   **When the base isn't the default branch,** two host behaviours change:
   - a closing keyword (`Closes #N`) doesn't link or close the ticket, so link it with a comment naming the pull request (step 3);
   - workflows that trigger only on pull requests to the default branch don't run. Start them by hand where they allow it (`gh workflow run <file> --ref <branch>`), and name any that can't run in the pull request body.

### 1. Cut the branch

1. `git fetch origin <base>`, so you branch off the latest commit.
2. `git checkout -b <branch> origin/<base>`, with a name from the task (`feat/<slug>`, `fix/<ticket>-<slug>`).
3. Never commit on the default branch or on the base branch itself. If HEAD is already an unpushed feature branch for this task, reuse it.

### 2. Commit as you go

Commit after each meaningful step that leaves the tree working.

- Before each commit, run the project's formatter, linter and pre-commit hooks on the changed files. Never skip hooks.
- Run the claims check on the commit message and on any comment the commit adds or rewrites. A commit message outlives the pull request.
- Follow the user's and the project's commit rules: message prefix, signing, author identity, trailers. If a tool injects an attribution trailer or footer that those rules don't ask for, leave it out.

### 3. Test once, push, open a draft pull request

1. **Run the full test suite for every affected package or module, once, here.** While iterating, run only the tests you are working on; the full suite is a gate, not a feedback loop. Don't go on with a failing test: fix it first.

   **Read the runner's own result line, not its exit code.** Many runners exit 0 when tests fail, or when the environment died mid-run. A missing result line means the run never finished: that is no measurement, never a pass.

2. `git push -u origin <branch>`.
3. `gh pr create --draft --base <base> --title "<title>" --body-file <file>`. The body is a short summary and a test plan. Every ticked test-plan box carries the command and its result; every unticked one says why it couldn't run. Run the claims check on the title and body first.
4. **Link the ticket and start CI.** Put `Closes #N` (or `Part of #N` for partial work) in the body. For partial work, or when the base isn't the default branch, also comment on the ticket naming the pull request; when the base isn't the default branch, start CI by hand too (step 0). Copy the ticket's labels where the project asks for that.

### 4. Optional: simplify

Skip this by default. Run a simplification pass only when the diff is large or structurally messy (many files, duplicated blocks, a new shared helper). It tends to find cosmetic improvements while review finds defects, and each pass costs a full re-test. If it changes anything, re-run the affected tests, commit and push.

### 5. Check the UI, when the change reaches it

Tests set values directly and never render the page, so they can't see a value the page drops on save, a button that needs a field the page hides, or a list that errors for one role.

- **Run it** when the diff changes something a person sees or does: pages, forms, menus, dialogs, front-end components, styles, templates, printed reports, or a permission change that alters what a role sees.
- **Skip it** for back-end-only logic, migrations with no visible effect, docs, CI and tests, and say so in the test plan ("UI check: not applicable").
- **When:** before the first review, so the reviewer sees the final code and the evidence. Again after a review round only if that round's fixes touched the UI.

Follow [ui-check](ui-check.md), in a subagent where you have one so browser snapshots stay out of this context. Bring the app up on this branch the way the project documents, including any upgrade step a restart doesn't cover, and test as the role the change targets, not only as an administrator. Post the result on the pull request: the plan, and pass or fail per step. If the app can't be brought up, say what couldn't be checked and why; never mark it passed.

A bug found here gets fixed (test first where a test can reach it), re-tested, committed and pushed, and the check runs again.

### 6. Review: hostile, in a fresh context

The review is always [hostile-review](hostile-review.md): ship only ever reviews the pull request it just opened, which is your own work.

1. **Decide whether the review gets posted on the pull request.** If your notes for this project don't say, ask once and remember the answer. Unposted, the reviewer runs the same passes and reports back to you.
2. **Run it in a fresh subagent, never in this context and never as a fork of it.** This context wrote the code and shares its blind spots; a fork inherits them too. Brief the reviewer with the pull request number, head SHA, base and ticket, and tell it to follow hostile-review.
3. **The reviewer is read-only on the repository.** Put this in every brief: it may read files, run read-only commands and the tests, write scratch files **outside** the repository, and post its review. It must not edit files in the working tree or change git state (no checkout, switch, stash, reset, commit, merge or push); it reads other revisions with `git show <sha>:<path>`. A reviewer that moves the tree can silently revert the fix it is judging, or change the code under a running test.
4. **Posted reviews carry a formal verdict** (approve, request changes or comment), not a plain comment. On your own pull request the host refuses an approval, so it is posted as a comment whose first line says `**Approve**`.
5. **Draft pull requests:** some review tools skip drafts. Pass the number explicitly; don't mark the pull request ready just to get it reviewed.

**Round 2 and later** use a **new** fresh subagent (a continuing reviewer defends its own findings) in hostile-review's re-review mode. Brief it with the round number, the head the previous round reviewed and the current head, the previous review and the reply to each finding, and, for a stacked pull request, the merge commits that brought in the pull request below, which it excludes.

### 7. Address the review

Follow [answer-review](answer-review.md). In short: take a failure baseline by test name before touching code, judge every finding against the code at head before fixing any, state each fix's blast radius and re-run the union, commit one concern at a time, never make a test pass by making it test less, re-check anything whose baseline moves (versions, upgrade-only data), push, wait for CI, reply to every thread, and run the claims check on every reply.

### 8. The review loop

Fixes written to answer a finding get the least scrutiny of any code and can be the riskiest change in the pull request. So after each round of fixes, the review runs again on what changed.

1. After pushing the fixes, re-run the UI check if they touched the UI, then go back to step 6.
2. **Exit** when a round has **no blocking findings**. Fix and reply to its nits, push, and go to step 9 without another round. Nits alone never start a round.
3. **Skip a round** when the fixes changed only prose (docs, comments, the pull request body). Say so in the round comment. On a stacked pull request, a delta made only of clean merges from the pull request below gets no round either; re-run this pull request's tests on the merged head instead.
4. **At most 3 rounds.** If round 3 still has blocking findings, address what you can, push, post a comment listing each one still open with its review link and why it is unresolved, and go to step 9. A fourth round needs the user's go-ahead.
5. Name each round in its comment: `Review round 2 (re-review of <prev-head>..<head>)`.

### 9. Mark the pull request ready

A draft never reaches anyone's review queue, so the work looks delivered while nobody can see it. The run isn't done until the pull request is out of draft.

All of these hold first. A failing one isn't where the run ends: go back, fix it (red tests or CI count as a review finding), push and return.

- the full suite passed for every affected module in step 3; if step 7 changed code it was re-run, and anything failing then was already failing at step 7's baseline (and is named as such);
- every fix is pushed, not just committed;
- the review loop has exited (no blocking findings, or the cap with the open findings posted);
- the UI check passed at the current head, or the body says why it didn't apply or couldn't run;
- **CI is green:** `gh pr checks <pr>` polled until nothing is pending, with no failures except ones shown to fail at the baseline and named as pre-existing;
- nothing known-broken or deliberately unfinished is left on the branch.

**CI isn't redundant with your tests.** It runs lint, security, dependency, packaging and version gates against the pushed tree. Two breaks only CI catches, because a fresh-install test passes them by construction: data or config that reloads only on upgrade and needed a version bump, and a version that has fallen to or below the base branch's while you worked. Re-read the base's version, not other pull requests'. Two branches that bump to the same version merge **cleanly**, so that collision is exactly the one git won't warn about.

```bash
gh pr ready <pr>
gh pr view <pr> --json isDraft,state   # expect isDraft false, state OPEN
```

Report the pull request number, its link and that it is out of draft. That ends the automatic run.

### 10. A teammate's review (after ready, when one arrives)

A teammate's review can drive the largest change a pull request gets after it is ready, and none of steps 6 to 9 sees it.

1. Address it with [answer-review](answer-review.md), as in step 7.
2. **If the fixes changed code, tests, data or config,** run one review round on them before telling the teammate it's done: step 6 in re-review mode, in a fresh subagent, over `<head the teammate reviewed>..<new head>`, with the teammate's points and your replies in the brief. The loop rules apply, counted separately for each teammate review. Re-run the UI check first if the fixes touched the UI.
3. The pull request stays ready. Reply to the teammate after the round exits, so they re-review code that has already survived it.

### 11. Before each merge

Everything above checked the pull request against the base as it was. What bites at merge is what moved since: siblings merging first, the base advancing, stacked pull requests retargeting. Several of these merge cleanly while being wrong. Run this when the user is about to merge, or asks whether it can merge, once per pull request, in merge order.

1. **Re-read the base.** `git fetch origin`. If it advanced since the last verified run, merge it in (merge, don't rebase) and re-run the suites of every module whose runtime files moved. A green run from before that merge proves nothing.
2. **Re-check versions against the base, not against other pull requests.** Where the project has a version that must strictly increase on upgrade, compare it with the base's now. At or below: re-bump to the next one above the base, and rename any migration folder with it, or the migration never runs. Whichever of two tied pull requests merges second re-bumps.
3. **Stacked pull requests:** merge bottom-up with a merge commit, not a squash, then delete the merged branch so the host retargets the next one. A retarget runs no CI, so start it (close and reopen, or dispatch by hand), and check whether it dismissed approvals before asking for new ones. If a lower one was squash-merged anyway, the next still carries its original commits: `git rebase --onto <base> <old-lower-head>`, force-push, and CI again.
4. **Mergeable now:** CI green on the current head, the approvals the project requires, the ticket linked (`gh pr view <n> --json mergeable,reviewDecision,closingIssuesReferences`).
5. **Comment on the pull request** with what was re-checked: the base merge, versions, suites with their counts, CI. If anything failed, say what, and don't call it mergeable.

## Local mode (no pull request)

For a repository with no remote, or a user who merges locally without pull requests. Every step keeps its purpose; only the host steps change.

1. **Base:** the **local** branch that will receive the merge. Find it from the task, then your notes for this repository, then, with a remote, the remote's default (`git symbolic-ref --short refs/remotes/origin/HEAD`, without the `origin/`). Use the current branch (`git symbolic-ref --short HEAD`) only when it isn't a task branch. Otherwise, or if unsure, ask, and record the answer.
2. **Branch:** always from the local base: `git checkout -b <branch> <base>`. With a remote, first `git fetch origin`. If the local base doesn't exist yet, create it from the remote (`git branch <base> origin/<base>`). If `origin/<base>` exists and the local base is behind it, fast-forward it (`git checkout <base> && git merge --ff-only origin/<base>`); if the two have diverged, ask. Reuse an existing branch for this task. Never commit on the base. Step 2 (commit as you go) applies unchanged.
3. **Test:** run the full suite once, as step 3.1. Also run locally what CI would run (lint, type checks, security and packaging checks), or name the ones that can't run here. Skip the push and the pull request; if a remote exists, push the branch only if the user wants a backup there.
4. **UI check:** step 5 as written, when the change reaches the UI. Put the result in the report instead of on a pull request.
5. **Review loop:** steps 6 and 8 on the branch. The fresh-context reviewer follows [hostile-review](hostile-review.md) in local mode over `<base>...<branch>` at the branch's head SHA, and reports back to you instead of posting. Address each round with [answer-review](answer-review.md) in local mode. The round loop and its cap are unchanged; findings still open at the cap go into the merge proposal.
6. **Before proposing the merge:** with a remote, fetch and bring the local base up to date as in item 2 (ask if they have diverged); then step 11.1 and 11.2 against the local base (skip the fetch when there is no remote). If the base moved while you worked, merge it into the branch and re-run the suite. Where the project has a version that must strictly increase on upgrade, compare it with the base's now and re-bump if it's at or below (two branches bumping to the same version merge cleanly, and the second's upgrade never runs).
7. **Propose the merge:** the suite passed at the current head, the review loop exited, nothing unfinished is left. Tell the user, in a few lines, what the branch does, the test, check and review results (and any finding still open), and the merge you propose: `git merge --no-ff <branch>` into the base, or the user's own rule. **Merge only on their yes,** then delete the branch if they want. Steps 9 and 10 don't apply.

## Without subagents

Steps 6 and 10 need a reviewer that didn't write the code. Without a subagent tool, don't review in this context. Push the draft, then give the user a ready-to-paste prompt for a fresh session: "Run a hostile review of pull request <n> at head <sha> following core/procedures/hostile-review.md from <clone or project path>; post it with a verdict." In local mode, there is no draft to push, so the prompt names the branch: "Run a hostile review of branch <b> at <sha>, base <base>, following core/procedures/hostile-review.md in local mode from <clone or project path>; report back with a verdict." Continue from step 7 when its review is in. If the user declines a fresh session, say plainly that no independent review was done, in the pull request body or, in local mode, in the merge proposal; never post a self-review formatted to look like one.

The UI check in step 5 can run in this context; it only costs more context.

## Local add-on

If `ship.local.md` exists in the local add-on folder, follow it after these steps. Steps that belong to one person or one project go there, for example:

- "When the task came from a coordinating session, send it a short done / blocked / waiting message at the end, and never ask questions on screen."
- "Before the full suite, drop leftover test databases from killed runs (names starting `test_`, none with live connections)."
- "Save browser screenshots under `<folder>`, never in the repository root."
- "Commit with the work identity `you@example.com` in this repository."
