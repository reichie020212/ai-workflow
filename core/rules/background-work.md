# Rule: waiting on background work

For anything long you start and leave running: a test suite, a build, a deploy, a data load, another agent.

- **Check the artifact, never just the process.** Log lines advancing, a result line, an output file growing.
  **Why:** a live process ID proves nothing: it may be hung, or waiting on the wrong thing.
- **Confirm it really started** within the first minute or two: the log exists and has its first lines.
  **Why:** a run that never started looks exactly like one that is still running.
- **Check again at a fixed interval** (every 30 minutes is a good default), and when a wait outlasts your turn, schedule the next check instead of trusting yourself to remember.
  **Why:** a stuck run costs nothing to notice early and a whole afternoon to notice late.
- **Stuck or dead:** stop it by its process ID, say so plainly, and start it again correctly.
  **Why:** a half-dead run can hold locks or write partial results that the next run trips over.
- **Don't wait on a process search that can match your own command.** On Linux (procps), `until ! pgrep -f my-tests; do …` never ends, because the waiting shell's own command line contains `my-tests`, and `pkill -f my-tests` kills the shell that runs it. BSD and macOS exclude the caller's ancestors, but a sibling or wrapper can still match. Wait on the artifact instead.
  **Why:** the loop looks healthy (something matches, so "it's running") while nothing is happening.
- **Write multi-step background scripts to a file** with a shebang, rather than a long one-liner, and guard every variable that could be empty before it reaches `grep` or `rm`.
  **Why:** an empty variable turns `grep "$f"` into a match on everything and `rm -rf "$d/"` into something worse.
