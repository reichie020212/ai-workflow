# Updating ai-workflow (instructions for an AI agent)

Your user asked you to update an existing install. Show what changed and apply it only on a yes.

1. **Read the install.** Open `.ai-workflow/installed.lock` in the project (or `~/.config/ai-workflow/installed.lock` for a user install). It records the repo, the commit, the kit, the tool, the target and the mode.
2. **Get the new version.** `<clone>` is a local clone of the repo: the one used to install, if the user knows where it is, else clone the `repo` URL from the lock to a place the user agrees to. Then `git -C <clone> pull`.
3. **Show what changed:**
   - `git -C <clone> log --oneline <commit>..HEAD -- core kits adapters`;
   - the entries in `<clone>/CHANGELOG.md` added since then.

   Summarise them for the user in plain words: what will behave differently for them.
4. **Preview:** run `<clone>/scripts/install.sh --update --project "<project dir>" --dry-run` (add `--target user` for a user-level install). It reads the kit, tool and target from the lock file.
5. **Apply on a yes:** run the same command with `--yes`.
   - If the installer stops because the user edited a vendored file in `.ai-workflow/`, show them the diff. Their options:
     - (a) keep their edit by moving it into a local add-on, then update;
     - (b) take the new version: delete the edited file, then update;
     - (c) merge by hand.

     Never discard an edit silently.
6. **Check it:** run `<clone>/scripts/doctor.sh --project "<project dir>"` (or `--user`) and report anything that isn't `ok`.
