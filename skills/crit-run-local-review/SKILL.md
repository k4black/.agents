---
name: crit-run-local-review
description: Open a private Crit review of agent work that the implementation agent can fix. Use for a local diff, branch, PR, or stack when the user asks for Crit or accepts an offer.
argument-hint: "[PR number or URL | stack OWNER/REPO#NUMBER | base..head] [review focus]"
---

# Review agent work in Crit

1. Read `crit-cli` for session and comment commands. Use the current diff or the named PR, range, stack, or part of a stack. Verify the stack order. For cloud work, use the published ref if it contains the intended changes.
2. For a stack or a requested story, follow the `crit-story` preparation and import steps. Start the range at the first selected PR's base. End it at the last selected PR's head. Use separate reviews for disjoint ranges. Cover the selected changes, key risks, and dependencies.
3. Add agent findings only when the user explicitly asks for a review. A request for a story alone produces a story without agent comments. Follow **Optional reviewer** below.
4. Run `crit` with the review target to open a diff. For an open review, attach with `crit --session <id> --no-open`. Give the user the review link. Keep this turn open until the command returns. If the shell yields a job ID, wait or poll that same job. The command returns the result when the user clicks **Finish Review**.
5. Keep feedback in Crit. When the user asks for fixes, address open threads in the original checkout or PR branch.
6. Write comments and replies as short bullets. Use `ste100` Simplified Technical English for story and comments. Reply with what you changed or checked.
7. Add `--resolve` to the reply for a completed fix, an answered question, or a thread that needs no action. Leave the thread open when work remains or the user needs to respond.

## Optional reviewer

Use `ponytail review` for diff simplifications. Use `ponytail audit` when the user asks to inspect the whole repository. If the user names a CLI or model, read `agent-cli`. Use the requested CLI and model in read-only mode. Give the reviewer the exact diff scope and ask for file, line, and finding text. Verify returned findings and add them to the target Crit session. If the user asks to add findings to an existing story, keep its scope and reuse its session. Report unavailable reviewers or models.
