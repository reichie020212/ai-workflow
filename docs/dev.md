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
