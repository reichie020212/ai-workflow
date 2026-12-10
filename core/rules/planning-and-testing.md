# Rule: planning and testing

- **Follow the approved plan.** Don't invent business logic or change data schemas the plan didn't ask for. If the plan is ambiguous, contradicts the code or looks wrong, stop and ask.
  **Why:** an improvised decision looks like the agreed one in the diff, and nobody reviews it as a decision.
- **Plan before building anything that touches more than two files:** research into a written file, then a plan (paths, approach, trade-offs, open questions), then the code.
  **Why:** a written plan is reviewable and survives a lost context; a plan in your head is neither.
- **Test first.** Write the failing test, make it pass with the least code, then tidy. A bug fix starts with a test that reproduces the bug.
  **Why:** a test written after the code tends to test what the code does, not what it should do.
- **Make the smallest change that reaches the outcome,** in the style of the code around it. Don't fix unrelated things in the same change; mention them instead. Don't rewrite working code without the user's agreement.
  **Why:** every extra line is something to review and something that can break; a rewrite throws away fixes nobody wrote down.
- **Iterate on targeted tests; run the full suite once as the gate,** for every affected module, before you call the work done.
  **Why:** the full suite is slow, so as a feedback loop it gets skipped; as a single gate it gets run.
- **Read the runner's result line, not its exit code.** Many runners exit 0 on failures or when the environment died. No result line means no measurement, never a pass.
  **Why:** an exit code of 0 from a run that never finished is the most convincing false pass there is.
- **Prove a test can fail.** Revert the fix (or delete the line the test pins) and re-run: if the test still passes, it isn't testing the fix.
  **Why:** a test that can't fail reads exactly like one that guards something.
- **A green run from before the latest merge of the base, or before your last fix, proves nothing** about the current head. Re-run, or call the property unverified.
  **Why:** the code it measured no longer exists.
- **Prove a failure is pre-existing** by running the same tests on the base before blaming it on the base.
  **Why:** "it was already failing" is the easiest wrong claim to make and the hardest for a reviewer to check.
- **Never delete or weaken a test without the user's approval.** A replacement covers the same scenarios, not just the same names.
  **Why:** making a test pass by making it test less is invisible in a green run.
- **Fail fast.** On an error you can't resolve in one focused attempt, stop and report it with the full output. Never retry silently or work around a check.
  **Why:** a workaround hides the problem from the one person who could fix it properly.
