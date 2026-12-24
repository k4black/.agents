---
name: context-doc
description: >-
  Create or update a concise living context and design note in `.context/` when work must
  resume across sessions, needs a handoff, or the user explicitly requests a note.
  Skip small tasks completed in one session.
license: MIT
---

# `.context/` Living Note & Design

Create a note only when work must resume across sessions, needs a handoff, or the user explicitly requests one. Skip small tasks completed in one session, such as a setting change or a simple fix. A ticket, PR, test run, or completed task alone does not justify a note. Update an existing matching note when its state changes.

Keep one file per track under the **main checkout's** `.context/` directory (`git worktree list --porcelain | awk '/^worktree / {print substr($0, 10); exit}'`) so deleting a worktree never deletes the note. Do not create separate `docs/design/` files — put design decisions in a `## Design` section of the same `.context/` note.

## Naming

Use `YYYYMMDD` creation date and keep the original filename when updating:
- Ticket: `.context/YYYYMMDD-<TICKET>-<short-title>.md` (e.g. `20261221-JBRes-11991-RL-training-bugs.md`)
- PR, no ticket: `.context/YYYYMMDD-<repo>-<pr>-<short-title>.md` (e.g. `20261221-retrieval-ml-254-RL-training-bugs.md`)
- Multiple PRs or no ticket/PR: `.context/YYYYMMDD-<short-title>.md`

## Rules

- Update in place. Replace stale facts instead of appending a diary.
- **Normal note:** target 30 lines; compress at 50 lines before adding more.
- **With `## Design` section:** target <=120 lines; every code claim must cite a verified `file:line`.
- Keep only facts that change the next session's decisions. Link logs, full tables, and HTML reports instead of copying them.
- Preserve active IDs, URLs, branches, worktrees, and reviewer session IDs. Exclude credentials.

## Template

```markdown
# <ticket or topic> — <goal>
Status: <current state> · <YYYY-MM-DD>
Next: <one concrete action>

## References
- <ticket, PR, branch, worktree, reviewer session>

## Decisions and evidence
- <locked decision or result> — <rationale, rejected alternative, metric, or link>

## Blockers
- <unresolved constraint and required action>

## Design (only for non-trivial features; resolve open choices with `grill-me` first)
- **Goals / Non-goals:** concise bullets
- **Verified facts:** `<file:line>` contracts and constraints
- **Approach & seams:** concrete interfaces/data flow and numbered phases
```

## Design flow (for larger features)

For larger or risky features, suggest adding a `## Design` section before coding. For small tasks, skip it.

1. **Research code:** Verify entry points, callers, and constraints with exact `file:line` citations.
2. **Grill:** Run `grill-me` to lock open decisions (capture rationale and rejected alternatives).
3. **Write `## Design`:** Add Goals/Non-goals, verified facts, testable seams, and numbered implementation phases.
4. **Optional review & visuals:** Offer `critique-loop` to stress-test the design before coding (check facts, seams, non-goals), and render an `html-artifact` visual view when requested (link it from `## References`).
