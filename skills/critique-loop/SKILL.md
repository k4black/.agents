---
name: critique-loop
description: >-
  Cross-model adversarial and ponytail review with Codex, Pi CLI, or OpenCode. Use when the user
  asks another CLI or model to review a plan, diff, PR, or Crit feedback, or to resume a reviewer
  session.
license: MIT
compatibility: >-
  Requires one authenticated agent CLI: Codex (`codex`), Pi (`pi`), or OpenCode (`opencode`).
  Run from inside a git repository on a feature branch.
allowed-tools: Bash(codex exec *) Bash(opencode run *) Bash(pi *) Bash(git add *) Bash(git commit *) Bash(git status *) Bash(git diff *) Bash(git log *) Bash(git rev-parse *) Bash(git branch --show-current)
argument-hint: "Task, PR/diff range, or reviewer session ID to resume"
---

# Cross-Model Critique Loop

Driver leads planning and implementation. An independent CLI and model (**navigator**) reviews plans, diffs, or PRs in read-only mode.

## Rules

- Invoke the navigator via `agent-cli`: non-interactive, read-only sandbox, stdin from `/dev/null`, different model from the driver.
- **Inspection vs fixes:** For inspection or review requests, report findings and stop. Apply changes only when the requested task includes fixes.
- **Resumable reviewer sessions:** Omit `--ephemeral` / `--no-session` when running a multi-pass review. Capture Codex's session ID (`thread.started.thread_id` via `--json` or stdout header) and resume with `codex exec resume <id>`. Store the session ID in chat and in the main checkout's `.context/` note. For Pi read-only calls (`--tools read,grep,find,ls`), pass the diff directly since Bash is excluded.
- **Ponytail check by default:** Probe for bugs, regressions, edge cases, boundary values next to limits, missing tests, and unnecessary complexity / over-engineering / dead code.
- **Never post public GitHub PR comments or reviews** from navigator output unless explicitly asked. Return findings in chat or add them to a private Crit session when requested.
- Do not write `.critique-loop/` scratchpad files.

## Flows

### 1. Plan review

1. Draft a minimal plan (Task, Context, numbered Approach with `file:line`, Verification commands, Open questions).
2. Send the plan to the navigator (new or resumed session). Require: 1-sentence assessment, numbered asks with `file:line`, final line `VERDICT: APPROVE | CHANGES_REQUESTED | BLOCK`.
3. Triage asks: resolve clear technical gaps directly; surface product/architecture trade-offs to the user (`grill-me` for non-obvious choices). Stop on `BLOCK` or missing verdict. Wait for user approval before coding.

### 2. Diff / PR review

1. Commit intended changes before a pre-PR review so `HEAD` matches the exact diff under review. Compute range (`PLAN_SHA..HEAD`, `<base>...HEAD`, or `git diff HEAD` for WIP) and pass the diff to the navigator (resuming the active reviewer session when present).
2. Require numbered asks with `file:line` and final line `VERDICT: APPROVE | CHANGES_REQUESTED | BLOCK`.
3. Report findings. If the task includes fixes, apply clear bugs and low-risk `ponytail` cuts, re-run affected tests/lint, and stop on `BLOCK` or unresolved trade-offs.

### 3. Follow-up after Crit review

When the user finishes a Crit review and asks to resume the reviewer:
1. Pull open Crit threads (`crit-cli`) and pass them with the updated diff to `codex exec resume <id>`.
2. Report findings, and when fixes are requested, apply them, reply/resolve in Crit, and report the final SHA and test status.
