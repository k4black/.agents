---
name: babysit-pr
description: >-
  Maintain a PR until merge-ready when the user requests fixes, monitoring, or PR babysitting
  (rebasing conflicts, fixing failing CI, and triaging/resolving bot review threads).
license: MIT
compatibility: Requires git and gh (GitHub CLI), authenticated with repo access.
---

# Babysit PR

Alternate between **review threads** and **CI checks** until both are clean. Read `references/gh-queries.md` for GraphQL and reply commands.

## Inspection vs maintenance rule

For inspection or status requests ("check actions status", "pull PR comments"), report findings and stop. Apply rebases, commits, pushes, or bot replies only when the requested task includes fixes or PR babysitting.

## Setup

Capture once (and refresh after every push): `gh pr view --json number,headRefName,baseRefName,url,mergeable,mergeStateStatus`.

## Step 1: Mergeability

- `UNKNOWN` -> wait 5s and re-check (up to 3x).
- `BEHIND` or `CONFLICTING`/`DIRTY` -> rebase onto base. Before resolving any conflict hunk, inspect commit messages/PRs on both sides to preserve both intents and avoid inventing new behavior. Resolve mechanical conflicts (lockfiles, imports, non-overlapping edits), run checks, and push `--force-with-lease` (never plain `--force`). Abort and ask on overlapping logic or API conflicts.
- `DRAFT` -> check comments and CI; ask before marking ready.
- `BLOCKED` -> check for unresolved review threads first; if none remain and checks are green, it needs human approval — report and stop looping.

## Step 2: Review threads (bots vs humans)

Fetch unresolved threads (`isResolved: false`) via GraphQL (`references/gh-queries.md`), including `author { __typename login }` and checking for human replies on bot-originated threads.

- **Bot-only threads** (bot author, no human replies):
  1. Verify on the merits — skip false positives.
  2. Fix valid issues in minimal conventional commits (no AI attribution) and push first.
  3. Reply with concise bullets (no pleasantries) and resolve the thread.
- **Human threads** (or bot threads with a human reply):
  1. **Never auto-reply, auto-resolve, or post public PR comments without explicit approval.**
  2. Ask if trade-offs exist, implement agreed fixes, and present drafted bullet replies for user approval.

## Step 3: CI checks & post-push wait

Run `gh pr checks --required` (fall back to `gh pr checks` if no required checks exist).

- **Failed:** fetch logs (`gh run view <run-id> --log-failed`), root-cause in code, verify locally, commit minimal fix, push, and refresh mergeability.
- **Pending / post-push watch:** follow `monitor-jobs` (15-minute wait, never 1-minute polling), then run one final pass of Steps 1-3.

## Stopping rules & summary

Stop and ask if: the same check fails 3x, a bot re-raises on the same lines after a reply, or a failure needs architectural judgment. Never merge the PR yourself.

Report: iterations, bot threads fixed/skipped, human threads needing approval, CI failures fixed, and final mergeable status.
