---
name: hostile-review
description: Adversarial review of YOUR OWN work: a pull request you authored, your uncommitted diff, a local branch, or the review step inside ship. The diff is presumed broken until proven correct, every claim (PR body, comments, test names, cited green runs) is treated as unverified, and each finding must carry a concrete failure scenario. Hostile toward the code, never the author. Do not use it on someone else's pull request; that gets a standard review. Triggers - "hostile review", "review my PR", "review my branch", the review phase of ship.
kit: developer
needs: [subagent, shell, gh]
command: true
---

# Hostile review

A review that starts from "this looks fine" finds nothing. This one starts from **"this is broken and the author has not yet shown otherwise"** and makes the diff earn its approval.

## When to use

Only for **your own work**: a pull request whose author is your login (`gh api user --jq .login`), your uncommitted or unpushed changes, a local branch, or the review step of [ship](ship.md). Uncommitted work has no author yet, so it is yours by definition.

**Why only your own:** this review costs several times a standard one (parallel finder passes, a refute pass, a check of every claim). It is worth that where you are the last line of defence before merge and self-review bias is strongest. On a teammate's pull request the author is still accountable and another person reviews it, so the extra passes mostly buy tokens.

Check authorship first, from the pull request itself:

```bash
gh pr view <n> --json author --jq '.author.login'
```

If the author is anyone else, **stop**. Run a standard review instead and say so. If a standard review turns up something systemic (a data-integrity or security hole, a whole class of the same bug), report it and ask the user whether to escalate that one pull request to a hostile review. Never escalate on your own.

## The stance

**Hostile to the code, courteous to the author.** Every sentence attacks a line of code, a claim or a gap, never a person: "this branch drops X", not "you dropped X". Hostility is a standard of *evidence*, not a tone.

1. **Presumption of guilt.** The diff is wrong until you have traced the path that makes it right. "Looks reasonable" is not a result.
2. **No claim is evidence.** Not the PR body, the commit message, a code comment, a test name, a cited green run, an earlier approval or the author's reply. Each is a hypothesis to falsify.
3. **A finding must be able to fail.** If you can't state inputs → wrong behaviour, you have a feeling, not a finding. Say so or drop it.

## Steps

### 0. Pin the tree down (first, every time)

**Local mode** (a branch or uncommitted work, no pull request): skip the `gh` call below. Compare against the **local** `<base>`, the branch the merge will land in, not `origin/<base>`; skip the fetch when there is no remote.

- **A branch:** the head is `git rev-parse <branch>`, the base is the branch it was cut from (ask if you can't tell), and the change is `git diff <base>...<branch>`. Read files with `git show <sha>:<path>` as below.
- **Uncommitted work:** the change is `git diff $(git merge-base <base> HEAD)`, which includes staged and unstaged edits, plus every new file from `git ls-files --others --exclude-standard`. Read those files from the working tree: this is the one exception to the rule below, because the change exists nowhere else. Record `HEAD` and say the review covers the working tree as it was at that moment.

A stale checkout is the largest source of invented findings, and the most damaging: a stale *base* makes correct work look like fiction, and nothing about such a finding looks wrong.

```bash
git fetch origin --quiet
gh pr view <n> --json headRefOid,baseRefName,mergeStateStatus,isDraft,changedFiles
git rev-list --count HEAD..origin/<base>    # how stale is the working tree?
```

- Read every file with `git show <head-sha>:<path>` or `git show origin/<base>:<path>`, never through the working tree. Never hand a subagent a repo-relative path: it resolves to whatever that checkout is.
- Cheap stale-read tell: a file much shorter than `git show origin/<base>:<path> | wc -l`.
- **Stay read-only on the repo.** Don't edit files or change git state (checkout, switch, stash, reset, commit, merge, push). Read another revision with `git show` or `git archive` into a scratch folder. Running the tests is fine.
  **Why:** a reviewer that edits the tree can silently revert the fix it is judging, or swap the code under a test run the author has going.
- Record the head SHA. Every finding is against that SHA, and the review says so.
- If you reviewed this pull request before and the head has moved, your earlier findings are unverified at head: re-check them, don't restate them.

Treat "X does not exist", "nothing calls this" and "there is no such constraint" as exactly what a stale tree produces. Re-check each one at the real base before publishing it.

### 1. Build the attack surface

Before reading for correctness, write down what the change claims to do and what it would take for that to be false.

1. From the PR body, the linked ticket and the diff summary, list every **falsifiable claim**: "no behaviour change", "existing rows unaffected", "all N tests pass", "matches the pattern in X".
2. Read the project's instructions files (root and touched folders). Their "known pitfalls" are attacks that already worked on this codebase: use each one as a checklist item.
3. List the files the diff *should* have touched and didn't. Absence bugs live there.

### 2. The finder passes

Run these as independent passes (parallel subagents where available, each given the head SHA and the `git show` rule). They overlap on purpose: each lens catches what another is blind to.

- **A. Falsify the claims.** Try to break each claim from step 1. A cited green test run is void if `git diff <cited-sha>..<head>` touches any runtime file. Check that every time, and report the citation as void rather than as evidence.
- **B. Correctness, adversarially.** For each changed function: what input makes it wrong? Empty collection, single element, duplicate key, missing field, unicode, a concurrent second call, a retry of the same request, boundary dates (month end, year end, leap day), the value just added to an enum.
- **C. Absences: what should be here and isn't.** There is no bad line to point at, so a diff reader misses these:
  - a change to stored or derived data with no migration for existing rows;
  - a migration that will never run, for example because the version it depends on wasn't bumped;
  - a new enum or selection value with no branch in every consumer that buckets it;
  - a new field that an import, sync or snapshot doesn't populate;
  - an access rule, permission or translation that is owed and missing;
  - an error path with no handler where its sibling has one;
  - a second write path that a duplicate check doesn't cover.
- **D. Tests: assume they are decorative.** For each new or changed test, ask "what edit to the implementation would leave this green?" If the answer is "the bug this change fixes", the test is theatre. Hunt for:
  - tests comparing two constants instead of real behaviour;
  - tests that never run: not collected, tagged out, or skipping themselves when an optional dependency is absent;
  - tests that build objects in memory where the real path persists them;
  - a fixture that already disables the very thing under test;
  - a shape assertion standing in for the total it is meant to protect;
  - deleted or weakened tests. Diff in both directions and count them.
- **E. Blast radius.** Search the whole repo for every reader of anything moved, renamed or deleted, including code that doesn't depend on the changed module, where the break only shows at runtime.
- **F. History.** Read `git log` and `git blame` for the touched lines, and the review comments on earlier pull requests that touched them. A rule someone already argued out here is the cheapest finding, and breaking it again is the most likely one.

### 3. The refute pass

Hostility raises recall; without this step it ruins precision, and a review that cries wolf gets ignored entirely. **Every candidate finding must survive an attempt to kill it.** Argue the author's side as hard as you argued against it:

- Re-read the code at head, in full context, not just the hunk.
- Is it pre-existing rather than introduced here?
- Does a guard, constraint, caller-side check or framework behaviour already make it impossible? Name it and cite it.
- Is it intentional and documented (a decision record, a "do not flag" list, an inline reason)?
- Would a linter, formatter, type checker or CI step catch it anyway?

| Result | Meaning | Publish? |
|---|---|---|
| **Confirmed** | You traced the failing path end to end and can state inputs → wrong result. | Yes, blocking or not. |
| **Plausible** | The mechanism is real but reachability isn't verified. | Yes, labelled `(plausible)` with what you couldn't verify. |
| **Refuted** | Something prevents it, or it is pre-existing or intentional. | No. If you nearly filed it, a one-line "checked and clear" note earns trust. |

**Never publish an unlabelled guess.** Overstating confidence is the one way a hostile review does more harm than a lazy one.

### 4. Write it up

Each finding carries, in this order:

1. `file:line` at the reviewed head SHA.
2. One sentence naming the defect.
3. **The failure scenario:** concrete inputs or state → wrong output, crash or silent corruption, with reproducing steps if you have them.
4. Why it isn't caught today (which test passes anyway, which linter is silent).
5. The smallest fix you would accept.

Most severe first. **Never trim the list to look tidy:** if there are 13, report 13. Add a short **"Checked and cleared"** section listing what you attacked and couldn't break, and the mechanism that saved it. It shows which parts of the review were really exercised, and it keeps a hostile review from reading as a hit job.

If the project has a review guide (a `REVIEW.md` or similar), its format wins over this one.

### 5. Land a verdict

**Local mode:** there is nothing to post. Report the findings and the verdict to whoever asked for the review (the user, or [ship](ship.md)), with the verdict on the first line exactly as below.

A plain comment carries no verdict: the pull request still shows as un-reviewed. Always submit a formal review:

| Verdict | Command | When |
|---|---|---|
| **Approve** | `gh pr review <n> --approve --body-file <f>` | Nothing blocking; nits are fine, say so. |
| **Request changes** | `gh pr review <n> --request-changes --body-file <f>` | At least one finding that should be fixed before merge. |
| **Comment** | `gh pr review <n> --comment --body-file <f>` | No verdict to give: a partial review, a merged pull request, or **your own pull request** (the host rejects self-approval). |

- Put the verdict on the **first line of the body** too (`**Request changes** — 3 findings.`), so it survives notification digests that drop the review state.
- Write the body to a temp file and pass `--body-file`. Review bodies hold backticks and newlines that a quoted shell string mangles.
- Post inline comments per finding, and the verdict review as the summary.
- After fixes, review again with an updated verdict. An outstanding "changes requested" blocks until a later approval replaces it.
- When the report is your deliverable, say **which verdict you submitted**, not only what you found.

### Round 2 and later (re-review)

[ship](ship.md) loops review and fixes until a round has no blocking findings, for at most 3 rounds. From round 2, you are given the round number, the head the previous round reviewed (`<prev-head>`), the current head, the previous review and the reply to each finding. The question becomes: are the findings really fixed, and did the fixes break anything? Fixes written to answer a review get the least scrutiny of any code, so here they get the most.

1. **Verify every previous finding at the current head:**
   - fixed: cite the commit and the line, and confirm the test the reply names would fail without it;
   - not fixed;
   - or fixed in a way that creates a new problem.

   A reply that declined a finding is a claim like any other. Re-file it only if you can show the reply is wrong, with a failure scenario.
2. **Attack the delta in full:** run steps 1–3 on `git diff <prev-head> <head>`. A merge of the base branch is in scope only where it touches this change's own files or behaviour.
3. **Read the rest as context only.** Don't re-review code the previous round cleared and the delta didn't touch. A finding there must be new, with a failure scenario.
   - **Stacked pull requests:** review this change's own commits (`git log --no-merges --first-parent <prev-head>..<head>`), plus what each merge resolved beyond a clean merge (`git show --remerge-diff <merge>`). File a finding about merged-in code only when it breaks this change.
4. **Verdict on the same scale.** With no blocking findings, line 1 reads `**Approve**`, with nits listed as non-blocking; on your own pull request it is still posted as a comment. That line ends ship's loop: don't hold it back for a nit, and don't grant it while a blocking finding stands.
5. Head the body `**Round N re-review** of <prev-head>..<head>` and list the previous findings with their status before any new ones.

### What not to file

Hostile means *demanding*, not *pedantic*. These are not findings, and filing them costs you trust you will need for a real one:

- style a formatter owns; errors CI already catches;
- pre-existing issues on lines the change didn't touch (mention in passing at most);
- "add more tests" with no named uncovered scenario;
- speculative refactors, taste, and architecture the project already decided (check its decision records first);
- a rewrite of working code. If you think one is warranted, make the case; don't file it as a defect.

The bar: **would a senior engineer on this codebase change the code because of this note?**

### Self-check before publishing

- [ ] Every file read via `git show <sha>:<path>`, never the working tree (except uncommitted work, step 0).
- [ ] Head SHA stated in the review body.
- [ ] Every finding has a failure scenario, not just a smell.
- [ ] Every finding survived the refute pass; every unverified one is labelled `(plausible)`.
- [ ] Every "X does not exist" re-checked at the real base.
- [ ] Deleted or weakened tests counted in both directions.
- [ ] A formal verdict submitted, and restated on line 1.
- [ ] Nothing in the text is aimed at the author rather than the code.

Plain wording helps: if the user has a writing-style skill (antislop 3.2.21 is the one this kit pins), apply it to the review body. It governs wording only; the finding shape, the full list and "Checked and cleared" stay.

## Without subagents

The finder passes run better in parallel, but the hard rule is about **context**, not speed: the review must not run in the context that wrote the code.

- If your tool has no subagents but this context did **not** write the change, run the finder passes one after another, here.
- If this context **did** write the change, stop. Give the user a ready-to-paste prompt for a fresh session: "Run a hostile review of pull request <n> (or branch <b>) at head <sha>, following core/procedures/hostile-review.md from <clone or project path>." Never review your own work in the same context.

**Why:** the context that wrote the code shares its blind spots. A fresh one is the review.

## Local add-on

If `hostile-review.local.md` exists in the local add-on folder, follow it after these steps.
