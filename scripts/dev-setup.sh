#!/usr/bin/env bash
# dev-setup.sh: one-time setup for working on this repo.
# Turns on the repo's git hooks (private-content gate, lint, tests).
# Identity: set user.name/user.email yourself, per repo, if they differ from
# your global git config: git config user.email <the address you publish under>
set -eu
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
git -C "$ROOT" config core.hooksPath .githooks
echo "hooks on: $(git -C "$ROOT" config core.hooksPath)"
for tool in gitleaks shellcheck; do
  command -v "$tool" >/dev/null 2>&1 || echo "missing: $tool (needed by the hooks)"
done
denylist="${AI_WORKFLOW_DENYLIST:-$HOME/.config/ai-workflow/denylist}"
[ -s "$denylist" ] || echo "missing: $denylist (copy examples/denylist.example and fill it in)"
