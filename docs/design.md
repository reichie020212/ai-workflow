# Design

## Why this exists

This workflow grew in daily use across two machines and a handful of AI sessions. By then it lived in a dozen places: global rules files, skills, scripts, scheduled jobs, notes, and a copy on a second machine. Two problems followed:
- it drifted, because every change had to be made by hand in each place;
- it couldn't be shared, because the rules were mixed through with one client's details.

This repo is the single, generic source. The author's own machines install from it, and anyone else's agent can adopt it.

## Done means

1. **Any AI or model can use it.** The core is plain Markdown. Tools with imports, skills or commands get thin adapters on top; a tool with none of those gets copy mode, where the kit's text is placed inside the one instructions file it reads.
2. **Any role can use it:** developer, manager, devops, and a minimal kit for everyone else. In this first version the developer kit is complete and the other three are outlines in progress.
3. **An AI that reads the repo knows how to adopt it into its current project.** Every entry point opens with a pointer to [ADOPT.md](../ADOPT.md). By default it installs into the current project, merging with what is there and showing a diff first.

## Layers

- **core/**: the brain, the rules and the procedures. Each is written once, and each rule keeps a one-line reason.
- **kits/**: which core files each role gets, plus the third-party skills it relies on, named with pinned versions and never copied.
- **adapters/**: generated, thin wrappers per tool. A wrapper says "follow this procedure, then your local add-on if you have one". A generator rebuilds them from each procedure's front matter, so they can't drift.
- **profiles/template/**: what a user's own client or project notes hold. Those details never enter this repo.
- **scripts/**: install, doctor, the adapter generator and the private-content gate.

## Anti-goals

- Leaking anything private. One leak in a public repo is permanent.
- A copy that drifts from what its author actually runs.
- A core that only makes sense in one tool.
- An install that silently overwrites someone's setup.
- Rules without their reason.

## The private-content gate

Every commit and push runs `scripts/check-private.sh`. It fails on:
- terms from a denylist kept outside the repo (the list itself is private);
- email addresses other than a placeholder;
- home-directory paths;
- anything a secret scanner flags.

With no denylist it refuses to run rather than pass.

## Approaches considered

1. **Extract the live, proven setup, make it generic, and run the author's own machines from it.** Chosen: it is the only option that keeps the repo true to what is used.
2. **A written guide only.** Rejected: it would drift from real use within weeks.
3. **A plugin for one tool.** Rejected as the core: it ties the core to that tool. It may come later as one adapter.
