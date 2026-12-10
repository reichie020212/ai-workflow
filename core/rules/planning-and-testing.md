# Rule: planning and testing

- **Follow the approved plan.** Don't invent business logic or change data schemas the plan didn't ask for. If the plan is ambiguous, contradicts the code or looks wrong, stop and ask.
- **Plan before building anything that touches more than two files:** research into a written file, then a plan (paths, approach, trade-offs, open questions), then the code.
  **Why:** a written plan is reviewable and survives a lost context; a plan in your head is neither.
- **Test first.** Write the failing test, make it pass with the least code, then tidy. A bug fix starts with a test that reproduces the bug.
- **Make the smallest change that reaches the outcome,** in the style of the code around it. Don't fix unrelated things in the same change; mention them instead. Don't rewrite working code without the user's agreement.
- **Iterate on targeted tests; run the full suite once as the gate,** for every affected module, before you call the work done.
- **Read the runner's result line, not its exit code.** Many runners exit 0 on failures or when the environment died. No result line means no measurement, never a pass.
- **Prove a test can fail.** Revert the fix (or delete the line the test pins) and re-run: if the test still passes, it isn't testing the fix.
- **A green run from before the latest merge of the base, or before your last fix, proves nothing** about the current head. Re-run, or call the property unverified.
- **Prove a failure is pre-existing** by running the same tests on the base before blaming it on the base.
- **Never delete or weaken a test without the user's approval.** A replacement covers the same scenarios, not just the same names.
- **Fail fast.** On an error you can't resolve in one focused attempt, stop and report it with the full output. Never retry silently or work around a check.
  **Why:** a workaround hides the problem from the one person who could fix it properly.
