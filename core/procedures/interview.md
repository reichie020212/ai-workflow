---
name: interview
description: Interview the user to turn a rough spec into an implementation-ready one. Reads the spec file, asks non-obvious questions about implementation, UI and UX, edge cases, trade-offs and acceptance criteria until nothing important is open, then confirms an outline and rewrites the spec. Triggers - "interview me", "expand this spec", "make this spec implementation-ready", /interview <spec-file>.
kit: developer
needs: []
command: true
---

# Interview

A spec written in one sitting leaves out the decisions its author hasn't noticed yet. An interview finds them before they become rework.

## When to use

When the user hands you a rough spec, ticket or idea file and wants it ready to build. The argument is the spec file's path.

## Steps

1. **Read the spec file** and whatever it points at: linked tickets, the code it names, neighbouring features.
2. **Interview the user.** Use your tool's question feature if it has one (multiple choice where the options are clear), otherwise plain questions.
   - Ask **non-obvious** questions about anything: technical approach, UI and UX, edge cases, failure modes, trade-offs, data that already exists, and acceptance criteria. Skip what the spec or the code already answers.
   - A few questions at a time, each building on the last answer.
   - Keep going until nothing important is open.
3. **Hand-built UI** (custom components, styles, printed reports, dashboards, as opposed to the framework's stock forms and lists):
   - ask where its look comes from: the existing theme, neighbouring screens, or a brief from the user;
   - add acceptance criteria for its states (empty, loading, error), keyboard use, focus and contrast.

   If the user has UI-quality skills (this kit pins antislop 3.2.21, with its UI and accessibility parts), load them for this. Stock framework views follow the framework's own conventions; skip this step for them.
4. **Before writing,** summarise the final spec outline and ask the user to confirm it.
5. **Rewrite the spec file** with the result, well structured with headings. Keep every decision, edge case and acceptance criterion; use plain wording and no filler.

**Why confirm before writing:** an outline costs the user a minute to correct, while a rewritten spec built on one misread answer costs a second interview.

## Local add-on

If `interview.local.md` exists in the local add-on folder, follow it after these steps. Framework-specific rules belong there, for example "stock views in this project follow <framework> conventions".
