---
name: start
description: Start substantial implementation work in a clean worktree with repo, ticket, and PR context loaded.
argument-hint: "<YouTrack ticket, PR URL/number, or short task title>"
---

# Start Task

Prepare a grounded, isolated workspace before editing code.

1. **Resolve main checkout:** `MAIN_ROOT=$(git worktree list --porcelain | awk '/^worktree / {print substr($0, 10); exit}')`. Store and read `.context/` under `$MAIN_ROOT/.context/` so notes survive worktree deletion.
2. **Read orientation docs:** Read `README.md`, `AGENTS.md`/`CLAUDE.md`, and any matching note in `$MAIN_ROOT/.context/`.
3. **Fetch remote context:**
   - YouTrack ticket given -> fetch title, description, and comments.
   - GitHub PR given -> `gh pr view <num> --json title,body,headRefName,baseRefName,headRefOid,url,state,comments`, fetch its head ref, and verify the worktree `HEAD` matches `headRefOid` before editing.
4. **Create or reuse worktree:**
   - When the main checkout is on `main`/`master` or busy, run `wt-new <short-title> [branch] [base]` (creates `<repo>-YYYYMMDD-<short-title>` or reuses an existing checkout for that branch).
   - Keep a separate `.venv` by default (reusing `uv` cache) so editable installs stay isolated. Pass `--share-venv` only when the repo has no editable package install.
5. **Sync context if needed:** Update an existing matching note. Create a note with `context-doc` only when work must resume across sessions, needs a handoff, or the user explicitly requests one. Skip new notes for small tasks completed in one session. For larger or risky features that need a note, suggest adding a `## Design` section (with `grill-me`) before coding.
6. **Report state (<=5 bullets):** ticket/PR, branch + worktree path, context note path if present, key constraints, and first step (use `grill-me` if key decisions are open).
