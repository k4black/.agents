---
name: ship
description: Run the full-branch pre-PR quality gate, push, open or update the PR, sync context, and offer a Crit story.
argument-hint: "[draft | ready | base-branch]"
disable-model-invocation: true
---

# Ship PR

Review the exact commit that will be pushed so incremental bloat and regressions never ship.

1. **Format, lint, and test:** Run the repo's formatter, linter/typecheck, and relevant tests. Fix failures first.
2. **Commit intended changes:** Stage and commit all intended edits with Conventional Commits (<=72 chars, no AI attribution) so `HEAD` matches the exact code under review.
3. **Full-branch `ponytail review`:** Check `git diff --stat <base>...HEAD`, load `ponytail` (`references/review-audit.md`), and audit the full branch diff (including boundary values next to limits and bloated docs/tests).
4. **Cross-model `critique-loop`:** Load `critique-loop` and run (or resume) the navigator CLI on `<base>...HEAD`.
   - Stop on `VERDICT: BLOCK`, missing verdict, or unresolved findings requiring user input.
   - If fixes are applied, re-run affected checks, commit them, and re-run the review until the final SHA receives `VERDICT: APPROVE`.
5. **Push and open/update PR:** Push the branch (`--force-with-lease` only after rebase). Open or update the PR with Conventional Commit title and only **Why** and **What** bullet sections.
6. **Sync `.context/`:** Update the note under the main checkout's `.context/` with PR link, final SHA, reviewer session ID, and status.
7. **Offer a Crit story:** Ask if the user wants a **Crit story** via `crit-review` (Local mode); wait for approval.
