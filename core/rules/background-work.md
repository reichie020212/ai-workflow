# Rule: waiting on background work

For anything long you start and leave running: a test suite, a build, a deploy, a data load, another agent.

- **Check the artifact, never just the process.** Log lines advancing, a result line, an output file growing. A live process ID proves nothing: it may be hung, or waiting on the wrong thing.
- **Confirm it really started** within the first minute or two: the log exists and has its first lines.
- **Check again at a fixed interval** (every 30 minutes is a good default), and when a wait outlasts your turn, schedule the next check instead of trusting yourself to remember.
- **Stuck or dead:** stop it by its process ID, say so plainly, and start it again correctly.
- **Never gate on a process search that matches your own command.** `until ! pgrep -f my-tests; do …` never ends, because the waiting shell's own command line contains `my-tests`; `pkill -f` the same way kills the shell running it.
- **Write multi-step background scripts to a file** with a shebang, rather than a long one-liner, and guard every variable that could be empty before it reaches `grep` or `rm`.
