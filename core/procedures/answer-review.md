---
name: answer-review
description: Apply code-review feedback to a pull request (a teammate's review, a bot's comments, inline threads, or the review step inside ship) without leaving the pull request more broken than before. Records a failure baseline first, judges each comment before touching code, re-runs the same suites and requires the failing set to be a subset of the baseline, and counts "done" only when CI is green. Triggers - "address the review", "address the comments", "apply the review feedback", "the reviewer said", "fix the review findings", a pasted review or comment link.
kit: developer
needs: [subagent, shell, gh]
command: true
---

# Address review feedback

Applying review comments is where pull requests break. The work feels like tidying (small, local, obviously right edits), so it gets none of the checking the original change got. A "fix" for finding 3 quietly breaks what finding 1's fix relied on, nobody re-runs the suite because "it was green an hour ago", and the reviewer's next round is about damage instead of the feature.

## When to use

Whenever you apply review feedback to a pull request: from a teammate, a bot, inline threads, or the review loop inside [ship](ship.md).

## The one rule

> **After the round, the set of failing tests must be a subset of the set that was failing before it. A test that fails now and passed before is a regression, and the round isn't done.**

That makes "no regression" checkable rather than a feeling. It is also why step 1 can't be skipped: without a baseline you can't tell a failure you caused from one that was already there.

## Steps

### 1. Record a baseline before touching anything

Keep these where you can compare against them later:

1. The SHA you start from (`git rev-parse HEAD`) and the pull request's head SHA.
2. CI state now (`gh pr checks <pr>`). A check failing before you start isn't yours; one failing after is.
3. **The names of the failing tests now**, for every package or module the pull request touches, not just the count.
   **Why:** counts hide swaps. One test starting to fail while another starts passing leaves the total unchanged.

You may cite an earlier green run instead of re-running an expensive suite, but only if it ran at this exact SHA and no commit has landed since. Say which run you are citing.

**If the baseline is already red, say so before you start.** Pre-existing failures are the reviewer's context too, and finding them mid-round makes your fixes look like the cause.

### 2. Read every comment and judge it before fixing anything

List all the threads first. Resolving them one at a time as you read invites a fix whose blast radius you haven't seen yet.

```bash
gh pr view <pr> --json reviews,comments
gh api repos/{owner}/{repo}/pulls/<pr>/comments --paginate   # inline threads
```

Put each comment in exactly one bucket:

| Bucket | Meaning | What you do |
|---|---|---|
| **Valid, fix now** | A real defect, or a rule the project enforces | Fix it this round |
| **Valid, out of scope** | Real, but pre-existing or a different concern | Reply naming it; file an issue; don't widen this pull request |
| **Not valid** | The reviewer read a stale tree, missed a guard, or is mistaken | Reply with the evidence: `file:line`, or the test that proves it |
| **Unclear** | You can't tell what is asked | Ask on the thread; don't guess and rewrite |

**A reviewer isn't automatically right.** Check each claim against the code at the pull request's head (`git show <head-sha>:<path>`) before acting. A confident comment about a line that doesn't exist is common, especially from a stale checkout, and implementing it invents a bug.

**Nor automatically wrong.** If you find yourself explaining why three separate findings are all mistaken, re-read them: that pattern usually means the reviewer saw something real.

### 3. State each fix's blast radius before writing it

One line per fix, before the edit: what changes, and what else reads it. The suites you re-run in step 5 are the **union of those blast radii**, not just the modules whose files you opened.

**Why:** a fix inside a shared helper is a fix to every caller, and callers usually live in other modules whose suites nobody thinks to run. `git grep -n "<symbol>"` is cheaper than a review round.

### 4. One concern per commit

Commit each finding's fix separately, naming the finding.
**Why:** a fix that turns out wrong can be reverted without losing the others, and the reviewer can follow your answer finding by finding.

Follow the project's and the user's commit rules (signing, author, trailers); this procedure doesn't override them.

**Never make a test pass by making it test less.** If a comment invalidates a test's premise, don't delete, skip, loosen or narrow the test. Repoint it, keep the scenario, and say in the test where the coverage moved.
**Why:** a flat test count that hides dropped coverage is invisible in the diff, and no failing test will ever point at it.

Confirm before committing:

```bash
# compare test-name sets, not counts: a swap keeps the count identical
git show <baseline-sha>:<test file> | grep -oE '<test-name pattern>' | sort > before.txt
grep -oE '<test-name pattern>' <test file> | sort > after.txt
diff before.txt after.txt
```

### 5. Re-run, and compare against the baseline

Re-run the union of suites from step 3, then compare **failure sets**:

- **Failures now ⊆ baseline failures:** clean, go on.
- **Any new name:** a regression. Fix it or revert that fix; don't push and hope.
- **Fewer failures:** good, and worth reporting.

Two ways this step gets faked:

- **Believing an exit code.** Many runners exit 0 on failures, or on a dead container. Read the runner's own result line. If there isn't one, the run never finished: that is "no measurement", never a pass.
- **Touching git or the working tree while a suite runs.** A runner that mounts the repo reads your edits mid-run, so the result describes a tree that never existed. Read other revisions with `git show <ref>:<path>`.

### 6. Re-check anything whose baseline moves

Some findings concern a value that changes between the review and your fix. Re-check these now:

- **Version numbers** that must exceed the base branch's: re-read the base. One that was ahead when the review was written may be level or behind now. Git won't warn you: an identical version on two branches merges cleanly.
- **Anything derived from the base branch:** `git fetch` first. "X does not exist" may just be a stale read.
- **Data or config that only reloads on upgrade or redeploy:** a change usually needs a version bump or migration too, and fresh-install tests can't catch its absence.

### 7. Push, then wait for CI

```bash
gh pr checks <pr>      # poll until nothing is pending
```

**"Done" means CI is green, not "the tests passed on my machine".** CI runs lint, security, version and packaging gates that no local test touches.

A failing check is part of this round: go back to step 2 and treat it as another finding. A check that was already failing at baseline gets named as pre-existing, not fixed silently or left looking like yours.

### 7b. On your own pull request, get the fixes reviewed independently

Fixes written to answer a review get the least scrutiny of any code, yet a teammate's review can drive the largest change a pull request gets after it is marked ready.

When the pull request is **yours** and this round's fixes changed code, tests, data or config, run one independent review round on the fixes before telling the reviewer you're done:

- a **fresh** context runs [hostile-review](hostile-review.md) in re-review mode against `<head the reviewer saw>..<new head>`, with the reviewer's points and your replies in its brief;
- loop as [ship](ship.md) does: stop at a round with no blocking findings, skip a round that changed only prose, at most 3 rounds, then the user decides;
- reply to the reviewer (step 8) afterwards, so they re-review code that has already survived it.

Skip this on a teammate's pull request: the author owns it. Skip it too when [ship](ship.md) called this procedure: ship's review loop (its steps 8 and 10) runs that round, and running it here as well would review the same fixes twice.

### 8. Reply to every thread, including the ones you didn't act on

A comment with no reply reads as ignored and comes back next round. For each thread, say which bucket it landed in and why, in one or two sentences.

Resolve the threads you actually addressed, never the ones you only disagreed with: those stay open for the reviewer to decide.

**Correct the pull request body when a finding proves it wrong**, and say you corrected it.

If the user has a writing-style skill (this kit pins antislop 3.2.21), apply it to replies, and to code comments this round wrote. Never touch comments the round didn't write.

### Don't

- **Re-review your own fixes in this context.** You will confirm your own reasoning. The independent round in step 7b runs in a fresh context; that's not self-review.
- **Widen the pull request.** An adjacent cleanup spotted mid-round is an issue, not a commit. It also invalidates your baseline.
- **Mark ready or ask for re-review before step 7 is green.**

### Report

In this order:
1. the verdict you addressed;
2. each finding with its bucket and resolution;
3. **baseline failures → current failures, by name**;
4. the CI state;
5. anything deferred, with its issue.

If you couldn't verify something, say which and why.

## Local mode (no pull request)

When [ship](ship.md) runs in local mode, or a reviewer's report on a local branch comes back to you:

- **The findings are the reviewer's report,** not pull request threads: skip the `gh` calls in steps 1 and 2.
- **Baseline (step 1):** the starting SHA and the failing test names; there is no CI state to record.
- **Step 2:** judge every finding as written, but there are no threads: an Unclear finding is a question for the user, replies go in the step-8 report, and an out-of-scope finding becomes an issue only where the project has a tracker (otherwise it is listed in the report).
- **Steps 3 to 6 apply unchanged.**
- **Step 7:** don't push unless the user wants a backup on a remote, and there is no CI to wait for. Done means the failure set at head is a subset of the baseline, and the checks in ship's local mode, item 3 (what CI would run, run locally), pass or are named as unable to run.
- **Step 7b:** if ship called this, its loop runs the next round. Otherwise run 7b as written, with [hostile-review](hostile-review.md) in local re-review mode over `<head the reviewer saw>..<new head>`, reporting back to you.
- **Step 8:** instead of replying on threads, put each finding with its bucket and resolution in your report back to ship or the user. Findings left open stay listed there.

## Without subagents

Step 7b needs a context that didn't write the fixes. If your tool has no subagents, stop after step 7 and give the user a ready-to-paste prompt for a fresh session, then come back for step 8 once that review is in: "Re-review pull request <n> from <head the reviewer saw> to <new head> with core/procedures/hostile-review.md, re-review mode; the reviewer's points and my replies are: <list>." In local mode, name the branch instead: "Re-review branch <b> from <head the reviewer saw> to <new head>, base <base>, with core/procedures/hostile-review.md in local re-review mode; the reviewer's points and my replies are: <list>. Report back." Never review the fixes in this context.

## Local add-on

If `answer-review.local.md` exists in the local add-on folder, follow it after these steps.
