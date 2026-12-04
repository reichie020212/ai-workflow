# Working on this repo

1. Run `scripts/dev-setup.sh` once. It turns on the git hooks:
   - **pre-commit:** `scripts/check-private.sh --staged`, then `scripts/lint.sh`;
   - **pre-push:** `scripts/check-private.sh --history`, then `bash tests/run.sh`.
2. Create your private denylist from `examples/denylist.example`. Without one the gate refuses to run, on purpose.
3. Run the tests with `bash tests/run.sh`.

Tools, with the versions the gate was built against:

| Tool | Version | Used by |
|---|---|---|
| gitleaks | 8.30.1 | `check-private.sh` (`gitleaks stdin`) |
| shellcheck | 0.12.0 | `lint.sh` |
| bash | 3.2 (macOS) and 5.x (Linux) | everything |

## Adding a procedure

1. Write `core/procedures/<name>.md` in the shape `scripts/lint.sh` checks (front matter, then When to use, Steps, Local add-on).
2. Add it to the kits that use it (`kits/*.md`, `procedures:`).
3. Run `scripts/gen-adapters.sh` and commit the generated wrappers with it. The tests fail while they are out of date.

If a skill or command doesn't appear in a Claude Code session, look first for a `skillOverrides` entry setting that name to `"off"` in `~/.claude/settings.json`: it hides the name with no error. Test what Claude Code loads with a clean configuration (`CLAUDE_CONFIG_DIR` or `HOME` pointed at an empty folder), because your own user-level skills, commands and plugins otherwise mix with the ones under test.
